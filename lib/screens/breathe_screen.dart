import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/l10n.dart';
import '../core/constants.dart';
import '../core/sound_service.dart';
import 'home_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// NAFAS OLISH USULLARI (BREATHING PATTERNS)
// ═══════════════════════════════════════════════════════════════════════════════

enum BreathePhase { ready, inhale, hold, exhale }

/// Har bir nafas olish usulining parametrlari
class BreathePattern {
  final String id;
  final String emoji;
  final int inhaleSeconds;
  final int holdSeconds; // 0 bo'lsa — hold yo'q
  final int exhaleSeconds;
  final Color color;

  const BreathePattern({
    required this.id,
    required this.emoji,
    required this.inhaleSeconds,
    required this.holdSeconds,
    required this.exhaleSeconds,
    required this.color,
  });

  int get totalCycleSeconds => inhaleSeconds + holdSeconds + exhaleSeconds;
}

const _patterns = [
  BreathePattern(
    id: 'basic',
    emoji: '🌬️',
    inhaleSeconds: 4,
    holdSeconds: 0,
    exhaleSeconds: 4,
    color: AppColors.shortBreakStart,
  ),
  BreathePattern(
    id: 'box',
    emoji: '🔲',
    inhaleSeconds: 4,
    holdSeconds: 4,
    exhaleSeconds: 4,
    color: AppColors.longBreakStart,
  ),
  BreathePattern(
    id: 'relaxing',
    emoji: '😌',
    inhaleSeconds: 4,
    holdSeconds: 7,
    exhaleSeconds: 8,
    color: AppColors.categoryStudy,
  ),
];

// ═══════════════════════════════════════════════════════════════════════════════
// BREATHE SCREEN
// ═══════════════════════════════════════════════════════════════════════════════

class BreatheScreen extends ConsumerStatefulWidget {
  const BreatheScreen({super.key});

  @override
  ConsumerState<BreatheScreen> createState() => _BreatheScreenState();
}

class _BreatheScreenState extends ConsumerState<BreatheScreen>
    with TickerProviderStateMixin {
  late AnimationController _breatheController;
  bool _isPlaying = false;
  BreathePhase _phase = BreathePhase.ready;
  int _selectedPatternIndex = 0;
  int _cycleCount = 0;
  Timer? _phaseTimer;

  BreathePattern get _pattern => _patterns[_selectedPatternIndex];

  @override
  void initState() {
    super.initState();
    _breatheController = AnimationController(
      vsync: this,
      duration: Duration(seconds: _pattern.inhaleSeconds),
    );
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _phaseTimer?.cancel();
    super.dispose();
  }

  void _startCycle() {
    _cycleCount++;
    // Fazalar: inhale → hold → exhale → inhale → ...
    _startInhale();
  }

  void _startInhale() {
    if (!_isPlaying) return;
    setState(() => _phase = BreathePhase.inhale);
    AppHaptics.light();
    _breatheController.duration = Duration(seconds: _pattern.inhaleSeconds);
    _breatheController.forward(from: 0.0).then((_) {
      if (!_isPlaying || !mounted) return;
      if (_pattern.holdSeconds > 0) {
        _startHold();
      } else {
        _startExhale();
      }
    });
  }

  void _startHold() {
    if (!_isPlaying || !mounted) return;
    setState(() => _phase = BreathePhase.hold);
    AppHaptics.medium();
    _phaseTimer?.cancel();
    _phaseTimer = Timer(Duration(seconds: _pattern.holdSeconds), () {
      if (_isPlaying && mounted) _startExhale();
    });
  }

  void _startExhale() {
    if (!_isPlaying || !mounted) return;
    setState(() => _phase = BreathePhase.exhale);
    AppHaptics.medium();
    _breatheController.duration = Duration(seconds: _pattern.exhaleSeconds);
    _breatheController.reverse(from: 1.0).then((_) {
      if (_isPlaying && mounted) _startCycle();
    });
  }

  void _stopBreathing() {
    if (!_isPlaying) return;
    _phaseTimer?.cancel();
    _breatheController.stop();
    _breatheController.value = 0.0;
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _phase = BreathePhase.ready;
      });
    }
  }

  void _toggleBreathing() {
    if (_isPlaying) {
      _stopBreathing();
    } else {
      setState(() {
        _isPlaying = true;
        _cycleCount = 0;
        _startCycle();
      });
    }
  }

  void _selectPattern(int index) {
    if (_isPlaying) return; // Ishlayotgan paytda almashtirib bo'lmaydi
    AppHaptics.selection();
    setState(() {
      _selectedPatternIndex = index;
      _cycleCount = 0;
    });
  }

  String _getPatternName(String id, AppLocalizations l10n) {
    switch (id) {
      case 'basic':
        return l10n.breatheBasic;
      case 'box':
        return l10n.breatheBoxTech;
      case 'relaxing':
        return '4-7-8 ${l10n.breatheRelax}';
      default:
        return id;
    }
  }

  String _getInstruction(AppLocalizations l10n) {
    if (!_isPlaying) return l10n.breatheTitle;
    switch (_phase) {
      case BreathePhase.inhale:
        return l10n.breatheInhale;
      case BreathePhase.hold:
        return l10n.breatheHold;
      case BreathePhase.exhale:
        return l10n.breatheExhale;
      default:
        return l10n.breatheTitle;
    }
  }

  String _getPatternDescription(BreathePattern p, AppLocalizations l10n) {
    final unit = l10n.lang == AppLanguage.ru ? 'с' : 's';
    if (p.holdSeconds > 0) {
      return '${p.inhaleSeconds}$unit - ${p.holdSeconds}$unit - ${p.exhaleSeconds}$unit';
    }
    return '${p.inhaleSeconds}$unit - ${p.exhaleSeconds}$unit';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(homeTabIndexProvider, (prev, next) {
      if (next != 2 && _isPlaying) {
        _stopBreathing();
      }
    });
    final l10n = ref.watch(l10nProvider);

    return SafeArea(
      child: Stack(
        children: [
          // Ambient background glow
          if (_isPlaying)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _breatheController,
                builder: (context, child) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          _pattern.color
                              .withValues(alpha: 0.15 * _breatheController.value),
                          Colors.transparent,
                        ],
                        radius: 1.5,
                      ),
                    ),
                  );
                },
              ),
            ),

          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      (constraints.maxHeight - 32).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Pattern tanlash kartochkalari
                    if (!_isPlaying) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: List.generate(_patterns.length, (i) {
                            final p = _patterns[i];
                            final isSelected = i == _selectedPatternIndex;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => _selectPattern(i),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12, horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? p.color.withValues(alpha: 0.15)
                                        : context.card,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected
                                          ? p.color.withValues(alpha: 0.5)
                                          : Colors.transparent,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(p.emoji,
                                          style: const TextStyle(fontSize: 24)),
                                      const SizedBox(height: 6),
                                      Text(
                                        _getPatternName(p.id, l10n),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected
                                              ? p.color
                                              : context.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _getPatternDescription(p, l10n),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: context.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 36),
                    ],

                    // Cycle counter
                    if (_isPlaying) ...[
                      Text(
                        '$_cycleCount',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _pattern.color,
                        ),
                      ),
                      Text(
                        l10n.breatheCycleSingular,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.textMuted,
                        ),
                      ),
                      const SizedBox(height: 52),
                    ],

                    // Breathing circle
                    GestureDetector(
                      onTap: _toggleBreathing,
                      child: AnimatedBuilder(
                        animation: _breatheController,
                        builder: (context, child) {
                          final scale = 1.0 + (_breatheController.value * 0.55);
                          final opacity =
                              0.5 + (_breatheController.value * 0.5);

                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 144,
                              height: 144,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    _pattern.color.withValues(alpha: opacity),
                                    _pattern.color
                                        .withValues(alpha: opacity * 0.6),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _pattern.color.withValues(
                                        alpha: 0.4 * _breatheController.value),
                                    blurRadius: 36 * _breatheController.value,
                                    spreadRadius: 8 * _breatheController.value,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _phase == BreathePhase.hold
                                    ? const Icon(
                                        Icons.pause_rounded,
                                        size: 48,
                                        color: Colors.white,
                                      )
                                    : Icon(
                                        _isPlaying
                                            ? Icons.spa_rounded
                                            : Icons.play_arrow_rounded,
                                        size: 48,
                                        color: Colors.white,
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 56),

                    // Instruction Text
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: Text(
                          _getInstruction(l10n),
                          key: ValueKey(_phase),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        _isPlaying ? l10n.breatheSubtitle : l10n.breatheStart,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: context.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
