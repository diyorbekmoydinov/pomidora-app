import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../core/l10n.dart';
import '../core/sound_service.dart';
import '../models/app_settings.dart';
import '../models/task.dart';
import '../models/user_profile.dart';
import '../models/virtual_plant.dart';
import '../providers/timer_provider.dart';
import '../providers/task_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/habits_provider.dart';
import '../providers/today_stats_provider.dart';
import '../widgets/timer_painter.dart';
import '../widgets/glass_card.dart';
import '../widgets/confetti_overlay.dart';
import 'music_screen.dart';
import 'streak_screen.dart';
import 'achievements_screen.dart';

class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({super.key});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen>
    with TickerProviderStateMixin {
  static const int _ironLockBonusCoins = TimerNotifier.ironLockBonusCoins;
  static const int _ironLockPenaltyCoins = 30;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _breathingController;
  late Animation<double> _breathingAnimation;
  late AnimationController _bgColorController;

  int _quoteIndex = 0;

  bool _wasRunning = false;
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _breathingAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );

    _bgColorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _randomQuote();
    if (ref.read(timerProvider).isRunning) {
      _pulseController.repeat(reverse: true);
      _breathingController.repeat(reverse: true);
      _wasRunning = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final pending = ref.read(timerProvider).pendingCompletion;
      if (pending != null) {
        _handleCompletionEvent(pending);
      }
    });
  }

  void _randomQuote() {
    _quoteIndex = Random().nextInt(15);
  }

  void _handleCompletionEvent(TimerCompletionEvent event) {
    if (!mounted) return;
    ref.read(timerProvider.notifier).consumePendingCompletion();

    for (final a in event.newAchievements) {
      if (mounted) {
        _showAchievementSnackbar(a);
      }
    }

    _randomQuote();
    if (event.completedMode == TimerMode.focus) {
      setState(() => _showConfetti = true);
    }
    _showCompletionDialog(
      event.completedMode,
      completedLocked: event.completedLocked,
    );
  }

  void _showAchievementSnackbar(Achievement achievement) {
    final l10n = ref.read(l10nProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Text(achievement.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.timerNewAchievement,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.warningLight,
                    ),
                  ),
                  Text(
                    '${achievement.getName(l10n)} — ${achievement.getDescription(l10n)} (+10 🪙)',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        backgroundColor: context.isDark
            ? AppColors.darkCardElevated
            : AppColors.lightTextPrimary,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _showCompletionDialog(TimerMode mode, {bool completedLocked = false}) {
    final l10n = ref.read(l10nProvider);
    final isWork = mode == TimerMode.focus;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        icon: Text(
          isWork ? '🎉' : '⏰',
          style: const TextStyle(fontSize: 48),
        ),
        title: Text(isWork
            ? l10n.timerCompletedFocusTitle
            : l10n.timerCompletedBreakTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isWork
                  ? l10n.timerCompletedFocusBody
                  : l10n.timerCompletedBreakBody,
              textAlign: TextAlign.center,
            ),
            if (isWork && completedLocked) ...[
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.4)),
                ),
                child: Text(
                  l10n.ironLockBonusEarned(_ironLockBonusCoins),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(l10n.timerWaitBtn),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(dialogCtx);
              ref.read(timerProvider.notifier).skipToNext();
            },
            icon:
                Icon(isWork ? Icons.coffee_rounded : Icons.play_arrow_rounded),
            label: Text(isWork ? l10n.timerBreakBtn : l10n.timerStartBtn),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _breathingController.dispose();
    _bgColorController.dispose();
    super.dispose();
  }

  /// Play bosilganda: agar Temir Intizom yoqilgan bo'lsa va faol vazifa tanlanmagan bo'lsa,
  /// avval majburiy vazifa tanlash/yozish oynasini ochamiz.
  void _handleStartPressed(TimerState timerState, AppSettings settings) {
    final notifier = ref.read(timerProvider.notifier);
    if (timerState.isRunning) {
      if (!timerState.isLocked) {
        notifier.pause();
      }
      return;
    }

    if (timerState.mode == TimerMode.focus && settings.ironLockEnabled) {
      final hasValidActiveTask = timerState.activeTaskId != null &&
          ref
                  .read(taskProvider)
                  .indexWhere((t) =>
                      t.id == timerState.activeTaskId && !t.isCompleted) !=
              -1;
      if (!hasValidActiveTask) {
        _showMandatoryTaskSheet();
        return;
      }
      notifier.start(locked: true);
    } else {
      notifier.start();
    }
  }

  /// Temir intizom uchun majburiy vazifa tanlash yoki shu yerning o'zida yangi vazifa yozish oynasi
  void _showMandatoryTaskSheet() {
    final taskNameController = TextEditingController();
    String? chosenTaskId;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) => StatefulBuilder(
          builder: (ctx, setSheetState) {
            final l10n = sheetRef.watch(l10nProvider);
            final activeTasks = sheetRef
                .watch(taskProvider)
                .where((t) => !t.isCompleted)
                .toList();
            final canStart = !isSubmitting &&
                (chosenTaskId != null ||
                    taskNameController.text.trim().isNotEmpty);

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.78,
              ),
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              decoration: BoxDecoration(
                color: context.isDark
                    ? AppColors.darkSurface
                    : AppColors.lightSurface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: context.textMuted.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.ironLockSelectTaskTitle,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.ironLockSelectTaskSub,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: context.textMuted,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Yangi vazifa kiritish
                    TextField(
                      controller: taskNameController,
                      autofocus: activeTasks.isEmpty,
                      style: TextStyle(color: context.textPrimary),
                      decoration: InputDecoration(
                        hintText: l10n.ironLockNewTaskHint,
                        prefixIcon: const Icon(Icons.add_task_rounded),
                      ),
                      onChanged: (v) {
                        setSheetState(() {
                          if (v.trim().isNotEmpty) {
                            chosenTaskId = null;
                          }
                        });
                      },
                    ),

                    if (activeTasks.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 220),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: activeTasks.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final Task t = activeTasks[i];
                            final selected = chosenTaskId == t.id;
                            return GestureDetector(
                              onTap: () {
                                AppHaptics.selection();
                                setSheetState(() {
                                  chosenTaskId = t.id;
                                  taskNameController.clear();
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primary
                                          .withValues(alpha: 0.15)
                                      : context.card,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primary
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(t.category.emoji,
                                        style: const TextStyle(fontSize: 18)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        t.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: context.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '🍅 ${t.completedPomodoros}/${t.estimatedPomodoros}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: context.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: !canStart
                            ? null
                            : () async {
                                setSheetState(() => isSubmitting = true);
                                try {
                                  String? targetId = chosenTaskId;
                                  final typed = taskNameController.text.trim();
                                  if (targetId == null && typed.isNotEmpty) {
                                    final created = await sheetRef
                                        .read(taskProvider.notifier)
                                        .addTask(name: typed);
                                    targetId = created.id;
                                  }
                                  if (targetId == null) return;
                                  if (!mounted) return;
                                  final timerNotifier =
                                      ref.read(timerProvider.notifier);
                                  timerNotifier.setActiveTask(targetId);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  timerNotifier.start(locked: true);
                                } finally {
                                  if (ctx.mounted) {
                                    setSheetState(() => isSubmitting = false);
                                  }
                                }
                              },
                        icon: const Icon(Icons.lock_rounded),
                        label: Text(l10n.ironLockStartBtn),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
          },
        ),
      ),
    ).whenComplete(() {
      Future.delayed(
          const Duration(milliseconds: 350), taskNameController.dispose);
    });
  }

  /// Favqulodda chiqish — foydalanuvchi qisqa jumlani yozib yoki 10s kutib chiqa oladi
  void _showEmergencySurrenderDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => EmergencyUnlockDialog(
        penaltyCoins: _ironLockPenaltyCoins,
        onConfirmUnlock: _executeEmergencyUnlock,
      ),
    );
  }

  Future<void> _executeEmergencyUnlock() async {
    if (!ref.read(timerProvider).isLocked) return;
    final l10n = ref.read(l10nProvider);
    await ref.read(timerProvider.notifier).emergencyUnlockAndStop();
    int deducted = 0;
    try {
      deducted = await ref
          .read(profileProvider.notifier)
          .applyLockPenalty(_ironLockPenaltyCoins);
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.ironLockPenaltyApplied(deducted)),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _getFormattedTodayDate(AppLocalizations l10n) {
    final now = DateTime.now();
    const monthsUz = [
      'yanvar',
      'fevral',
      'mart',
      'aprel',
      'may',
      'iyun',
      'iyul',
      'avgust',
      'sentabr',
      'oktabr',
      'noyabr',
      'dekabr'
    ];
    const monthsRu = [
      'янв',
      'фев',
      'мар',
      'апр',
      'мая',
      'июн',
      'июл',
      'авг',
      'сен',
      'окт',
      'ноя',
      'дек'
    ];
    const monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final dayIndex = (now.weekday - 1).clamp(0, 6);
    final dayName = l10n.shortDayNames.length > dayIndex
        ? l10n.shortDayNames[dayIndex]
        : '';
    final mIndex = (now.month - 1).clamp(0, 11);
    if (l10n.lang == AppLanguage.ru) {
      return '$dayName, ${now.day} ${monthsRu[mIndex]}';
    } else if (l10n.lang == AppLanguage.en) {
      return '$dayName, ${monthsEn[mIndex]} ${now.day}';
    } else {
      return '$dayName, ${now.day}-${monthsUz[mIndex]}';
    }
  }

  Color _modeStartColor(TimerMode mode, AppSettings settings) =>
      mode == TimerMode.focus ? settings.accentColor.startColor : mode.startColor;

  Color _modeEndColor(TimerMode mode, AppSettings settings) =>
      mode == TimerMode.focus ? settings.accentColor.endColor : mode.endColor;

  LinearGradient _modeGradient(TimerMode mode, AppSettings settings) =>
      mode == TimerMode.focus ? settings.accentColor.gradient : mode.gradient;

  @override
  Widget build(BuildContext context) {
    ref.listen<TimerCompletionEvent?>(
      timerProvider.select((s) => s.pendingCompletion),
      (prev, next) {
        if (next != null && next.id != prev?.id) {
          _handleCompletionEvent(next);
        }
      },
    );
    ref.listen<bool>(
      timerProvider.select((s) => s.isRunning),
      (prev, running) {
        if (running && !_wasRunning) {
          _pulseController.repeat(reverse: true);
          _breathingController.repeat(reverse: true);
          _wasRunning = true;
        } else if (!running && _wasRunning) {
          _pulseController.stop();
          _pulseController.reset();
          _breathingController.stop();
          _breathingController.reset();
          _wasRunning = false;
        }
      },
    );
    final timerState = ref.watch(timerProvider);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(profileProvider);
    final mode = timerState.mode;
    final isLockedActive = timerState.isLocked && timerState.isRunning;
    final modeStart = _modeStartColor(mode, settings);

    return SafeArea(
      child: Stack(
        children: [
          if (timerState.isRunning)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _breathingAnimation,
                builder: (context, _) {
                  return CustomPaint(
                    painter: BreathingGlowPainter(
                      color: modeStart,
                      intensity: _breathingAnimation.value,
                    ),
                  );
                },
              ),
            ),

          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        _buildHeader(profile, mode, settings, timerState),
                        const SizedBox(height: 14),
                        if (isLockedActive)
                          _buildLockedBanner()
                        else
                          _buildModeSelector(timerState, mode),
                        const SizedBox(height: 10),
                        _buildActiveTask(timerState,
                            isLockedActive: isLockedActive),
                        if (!timerState.isRunning &&
                            mode == TimerMode.focus) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              _buildIronLockToggleChip(settings),
                              _buildAmbientQuickChip(settings),
                            ],
                          ),
                        ],
                        const Spacer(flex: 2),
                        _buildTimerRing(timerState, mode, profile),
                        const SizedBox(height: 12),
                        Builder(
                          builder: (context) {
                            final quotes =
                                ref.watch(l10nProvider).motivationalQuotes;
                            final quote = quotes.isNotEmpty
                                ? quotes[_quoteIndex % quotes.length]
                                : '';
                            return Text(
                              quote,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: context.textMuted,
                                fontStyle: FontStyle.italic,
                              ),
                            );
                          },
                        ),
                        const Spacer(flex: 1),
                        if (!isLockedActive) ...[
                          _buildTodayGoal(),
                          const SizedBox(height: 10),
                        ],
                        _buildTodayProgress(settings),
                        const SizedBox(height: 12),
                        _buildControls(timerState, settings, mode),
                        const SizedBox(height: 10),
                        _buildSessionDots(timerState, settings, mode),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          if (_showConfetti)
            Positioned.fill(
              child: ConfettiOverlay(
                onComplete: () {
                  if (mounted) {
                    setState(() => _showConfetti = false);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // WIDGETS
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildLockedBanner() {
    final l10n = ref.watch(l10nProvider);
    return GestureDetector(
      onTap: _showEmergencySurrenderDialog,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.error.withValues(alpha: 0.22),
              AppColors.primary.withValues(alpha: 0.12),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_rounded, size: 16, color: AppColors.errorLight),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                l10n.ironLockActiveBanner,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.errorLight,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIronLockToggleChip(AppSettings settings) {
    final l10n = ref.watch(l10nProvider);
    final enabled = settings.ironLockEnabled;
    return GestureDetector(
      onTap: () {
        AppHaptics.selection();
        ref.read(settingsProvider.notifier).setIronLockEnabled(!enabled);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.primary.withValues(alpha: 0.15)
              : context.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: enabled
                ? AppColors.primary.withValues(alpha: 0.5)
                : context.dividerColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              enabled ? Icons.lock_rounded : Icons.lock_open_rounded,
              size: 15,
              color: enabled ? AppColors.primary : context.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              '${l10n.ironLockShort} ${enabled ? "ON (+15 🪙)" : "OFF"}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: enabled ? AppColors.primary : context.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmbientQuickChip(AppSettings settings) {
    final l10n = ref.watch(l10nProvider);
    final active = settings.ambientSound != AmbientSound.none;
    return GestureDetector(
      onTap: () {
        AppHaptics.selection();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MusicScreen()),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? AppColors.shortBreakEnd.withValues(alpha: 0.14)
              : context.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? AppColors.shortBreakEnd.withValues(alpha: 0.45)
                : context.dividerColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              active ? settings.ambientSound.emoji : '🎵',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(width: 5),
            Text(
              active ? settings.ambientSound.getLabel(l10n) : l10n.navMusic,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.shortBreakStart : context.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(UserProfile profile, TimerMode mode,
      AppSettings settings, TimerState timerState) {
    final currentLevel = getLevelForPomodoros(profile.totalPomodoros);
    final l10n = ref.watch(l10nProvider);
    final hasAmbient = settings.ambientSound != AmbientSound.none;
    final isLockedActive = timerState.isLocked && timerState.isRunning;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () {
            if (isLockedActive) return;
            AppHaptics.selection();
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StreakScreen()),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: profile.currentStreak > 0
                  ? AppColors.warning.withValues(alpha: 0.15)
                  : context.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: profile.currentStreak > 0
                    ? AppColors.warning.withValues(alpha: 0.35)
                    : context.dividerColor,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🔥', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 4),
                Text(
                  '${profile.currentStreak}',
                  style: TextStyle(
                    color: profile.currentStreak > 0
                        ? AppColors.warningLight
                        : context.textMuted,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),

        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '🍅 Pomidora',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: context.textPrimary,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _getFormattedTodayDate(l10n),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: context.textMuted,
              ),
            ),
          ],
        ),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () {
                if (isLockedActive) return;
                AppHaptics.selection();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MusicScreen()),
                );
              },
              onLongPress: () => _showAmbientSoundPicker(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: hasAmbient
                      ? AppColors.primary.withValues(alpha: 0.15)
                      : context.card,
                  shape: BoxShape.circle,
                  border: hasAmbient
                      ? Border.all(
                          color: AppColors.primary.withValues(alpha: 0.4))
                      : null,
                ),
                child: Icon(
                  Icons.music_note_rounded,
                  size: 20,
                  color: hasAmbient ? AppColors.primary : context.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                if (isLockedActive) return;
                AppHaptics.selection();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(currentLevel.emoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(
                      'Lv.${currentLevel.level}',
                      style: const TextStyle(
                        color: AppColors.primaryLight,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showAmbientSoundPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
        builder: (context, ref, child) {
          final settings = ref.watch(settingsProvider);
          final l10n = ref.watch(l10nProvider);
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.timerAmbientSound,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: AmbientSound.values.map((sound) {
                    final selected = sound == settings.ambientSound;
                    return GestureDetector(
                      onTap: () {
                        AppHaptics.selection();
                        ref
                            .read(settingsProvider.notifier)
                            .setAmbientSound(sound);
                        final timerState = ref.read(timerProvider);
                        if (timerState.isRunning &&
                            timerState.mode == TimerMode.focus) {
                          SoundService.playAmbient(sound);
                        } else if (sound != AmbientSound.none) {
                          SoundService.previewAmbient(sound);
                        } else {
                          SoundService.stopAmbient();
                        }
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary.withValues(alpha: 0.2)
                              : context.cardElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(sound.emoji,
                                style: const TextStyle(fontSize: 24)),
                            const SizedBox(height: 4),
                            Text(
                              sound.getLabel(l10n),
                              style: TextStyle(
                                fontSize: 12,
                                color: selected
                                    ? AppColors.primary
                                    : context.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModeSelector(TimerState timerState, TimerMode mode) {
    final l10n = ref.watch(l10nProvider);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: TimerMode.values.map((m) {
          final selected = m == mode;
          return Expanded(
            child: GestureDetector(
              onTap: timerState.isRunning
                  ? null
                  : () => ref.read(timerProvider.notifier).setMode(m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: selected
                      ? LinearGradient(
                          colors: [
                            m.startColor.withValues(alpha: 0.2),
                            m.endColor.withValues(alpha: 0.1),
                          ],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  border: selected
                      ? Border.all(color: m.startColor.withValues(alpha: 0.4))
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      m.emoji,
                      style: TextStyle(fontSize: selected ? 14 : 12),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        m.getLabel(l10n),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: selected ? m.startColor : context.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActiveTask(TimerState timerState, {bool isLockedActive = false}) {
    if (timerState.activeTaskId == null) return const SizedBox.shrink();

    final tasks = ref.watch(taskProvider);
    final idx = tasks.indexWhere((t) => t.id == timerState.activeTaskId);
    if (idx == -1) return const SizedBox.shrink();
    final task = tasks[idx];

    return AnimatedPressButton(
      onTap: () {},
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: context.isDark
                  ? task.category.color.withValues(alpha: 0.1)
                  : task.category.color.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: task.category.color.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(task.category.emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    task.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${task.completedPomodoros}/${task.estimatedPomodoros}',
                  style: TextStyle(
                    color: task.category.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                if (!isLockedActive) ...[
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      ref.read(timerProvider.notifier).setActiveTask(null);
                    },
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: context.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimerRing(
      TimerState timerState, TimerMode mode, UserProfile profile) {
    final settings = ref.watch(settingsProvider);
    final modeStart = _modeStartColor(mode, settings);
    final modeEnd = _modeEndColor(mode, settings);
    final screenSize = MediaQuery.of(context).size;
    final ringSize =
        min(screenSize.width * 0.65, screenSize.height * 0.34).clamp(180.0, 290.0);
    final timeFontSize = (ringSize * 0.23).clamp(38.0, 62.0);
    final l10n = ref.watch(l10nProvider);
    final activePlant = allVirtualPlants.firstWhere(
      (p) => p.id == profile.selectedPlantId,
      orElse: () => allVirtualPlants.first,
    );
    final plantScale = mode == TimerMode.focus && timerState.isRunning
        ? 0.85 + 0.3 * timerState.progress.clamp(0.0, 1.0)
        : 1.0;

    return ScaleTransition(
      scale: timerState.isRunning
          ? _pulseAnimation
          : const AlwaysStoppedAnimation(1.0),
      child: SizedBox(
        width: ringSize,
        height: ringSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(ringSize, ringSize),
              painter: TimerRingPainter(
                progress: timerState.progress,
                startColor: modeStart,
                endColor: modeEnd,
                glowColor: modeStart,
                trackColor: context.card,
                strokeWidth: 14,
              ),
            ),

            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (mode == TimerMode.focus) ...[
                  Tooltip(
                    message: activePlant.localizedName(l10n),
                    child: Transform.scale(
                      scale: plantScale,
                      child: Text(
                        activePlant.emoji,
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  timerState.formattedTime,
                  style: GoogleFonts.jetBrainsMono(
                    textStyle: TextStyle(
                      fontSize: timeFontSize,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                      letterSpacing: -1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: modeStart.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${mode.emoji} ${mode.getLabel(l10n)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: modeStart,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(
      TimerState timerState, AppSettings settings, TimerMode mode) {
    final l10n = ref.watch(l10nProvider);
    if (timerState.isLocked && timerState.isRunning) {
      return Column(
        children: [
          AnimatedPressButton(
            onTap: _showEmergencySurrenderDialog,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.card,
                border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4), width: 2),
              ),
              child: const Icon(
                Icons.lock_clock_rounded,
                size: 34,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _showEmergencySurrenderDialog,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.errorLight,
              side: BorderSide(
                color: AppColors.error.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.lock_open_rounded, size: 17),
            label: Text(
              l10n.ironLockEmergencyBtn,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ControlButton(
          icon: Icons.refresh_rounded,
          onTap: () => ref.read(timerProvider.notifier).reset(),
          color: context.textMuted,
          bgColor: context.card,
        ),
        const SizedBox(width: 24),
        AnimatedPressButton(
          onTap: () => _handleStartPressed(timerState, settings),
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _modeGradient(mode, settings),
              boxShadow: [
                BoxShadow(
                  color: _modeStartColor(mode, settings).withValues(alpha: 0.4),
                  blurRadius: 28,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              timerState.isRunning
                  ? Icons.pause_rounded
                  : (mode == TimerMode.focus && settings.ironLockEnabled
                      ? Icons.lock_rounded
                      : Icons.play_arrow_rounded),
              size: 40,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 24),
        _ControlButton(
          icon: Icons.skip_next_rounded,
          onTap: () => ref.read(timerProvider.notifier).skipToNext(),
          color: context.textMuted,
          bgColor: context.card,
        ),
      ],
    );
  }

  Widget _buildSessionDots(
      TimerState timerState, AppSettings settings, TimerMode mode) {
    final l10n = ref.watch(l10nProvider);
    final totalSessions = settings.sessionsBeforeLongBreak;
    final completedInSession = timerState.sessionPomodoros % totalSessions;
    final dotGradient = _modeGradient(mode, settings);
    final dotColor = _modeStartColor(mode, settings);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(totalSessions, (i) {
            final filled = i < completedInSession;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              width: filled ? 24 : 10,
              height: 10,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                gradient: filled ? dotGradient : null,
                color: filled ? null : context.card,
                boxShadow: filled
                    ? [
                        BoxShadow(
                          color: dotColor.withValues(alpha: 0.4),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          '$completedInSession/$totalSessions ${l10n.timerSessions}',
          style: TextStyle(
            fontSize: 12,
            color: context.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTodayGoal() {
    final goal = ref.watch(todayGoalProvider);
    final l10n = ref.watch(l10nProvider);
    final hasGoal = goal.trim().isNotEmpty;

    return GestureDetector(
      onTap: () {
        final controller = TextEditingController(text: goal);
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.timerGoalTitle),
            content: TextField(
              controller: controller,
              autofocus: true,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: l10n.timerGoalHint,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.timerCancel),
              ),
              FilledButton(
                onPressed: () async {
                  await ref
                      .read(todayGoalProvider.notifier)
                      .setGoal(controller.text);
                  ref.read(dailyLogProvider.notifier).refreshIfToday();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(l10n.timerSave),
              ),
            ],
          ),
        ).whenComplete(() {
          Future.delayed(const Duration(milliseconds: 350), controller.dispose);
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color:
              hasGoal ? AppColors.primary.withValues(alpha: 0.1) : context.card,
          borderRadius: BorderRadius.circular(14),
          border: hasGoal
              ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
              : Border.all(color: Colors.transparent),
        ),
        child: Row(
          children: [
            const Text('🎯', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.timerTodayGoal,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: hasGoal ? AppColors.primary : context.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasGoal ? goal.trim() : l10n.timerNoGoal,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: hasGoal ? context.textPrimary : context.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayProgress(AppSettings settings) {
    final l10n = ref.watch(l10nProvider);
    final todayStats = ref.watch(todayStatsProvider);
    final todayCount = todayStats.pomodoroCount;
    final goal = settings.dailyGoal;
    final progress = (todayCount / goal).clamp(0.0, 1.0);
    final todayMinutes = todayStats.focusMinutes;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Text(
            '📊',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${l10n.dailyToday}: $todayCount/$goal 🍅  ·  $todayMinutes ${l10n.dailyMinutes}',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: progress >= 1.0
                            ? AppColors.success
                            : AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: context.cardElevated,
                    valueColor: AlwaysStoppedAnimation(
                      progress >= 1.0 ? AppColors.success : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends ConsumerWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final Color bgColor;

  const _ControlButton({
    required this.icon,
    required this.onTap,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnimatedPressButton(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bgColor,
          border: Border.all(
            color: color.withValues(alpha: 0.15),
          ),
        ),
        child: Icon(icon, color: color, size: 26),
      ),
    );
  }
}

class EmergencyUnlockDialog extends ConsumerStatefulWidget {
  final int penaltyCoins;
  final Future<void> Function() onConfirmUnlock;

  const EmergencyUnlockDialog({
    super.key,
    required this.penaltyCoins,
    required this.onConfirmUnlock,
  });

  @override
  ConsumerState<EmergencyUnlockDialog> createState() =>
      _EmergencyUnlockDialogState();
}

class _EmergencyUnlockDialogState
    extends ConsumerState<EmergencyUnlockDialog> {
  final TextEditingController _phraseController = TextEditingController();
  Timer? _urgentTimer;
  int? _urgentSecondsLeft;
  bool _isUnlocking = false;

  @override
  void dispose() {
    _urgentTimer?.cancel();
    _phraseController.dispose();
    super.dispose();
  }

  String _normalizePhrase(String s) {
    return s
        .toLowerCase()
        .replaceAll('ё', 'е')
        .replaceAll(RegExp(r"['’`ʻʼ‘ˈʹ.,!?-]"), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  void _startUrgentCountdown() {
    if (_urgentTimer != null || _urgentSecondsLeft != null) return;
    setState(() => _urgentSecondsLeft = 10);
    _urgentTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = (_urgentSecondsLeft ?? 1) - 1;
      if (next <= 0) {
        timer.cancel();
        _urgentTimer = null;
        setState(() => _urgentSecondsLeft = 0);
      } else {
        setState(() => _urgentSecondsLeft = next);
      }
    });
  }

  Future<void> _unlockNow() async {
    if (_isUnlocking) return;
    setState(() => _isUnlocking = true);
    if (mounted) Navigator.pop(context);
    await widget.onConfirmUnlock();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      timerProvider.select((s) => s.isLocked),
      (prev, next) {
        if (prev == true && !next && !_isUnlocking && mounted) {
          Navigator.of(context).pop();
        }
      },
    );
    final l10n = ref.watch(l10nProvider);
    final coins = ref.watch(profileProvider.select((p) => p.coins));
    final targetPhrase = l10n.ironLockPhrase;
    final hasTyped = _phraseController.text.trim().isNotEmpty;
    final isMatched = _normalizePhrase(_phraseController.text) ==
        _normalizePhrase(targetPhrase);

    final String penaltyDescription;
    if (coins <= 0) {
      penaltyDescription = l10n.ironLockSurrenderNoCoins;
    } else if (coins < widget.penaltyCoins) {
      penaltyDescription = l10n.ironLockSurrenderPartialCoins(coins);
    } else {
      penaltyDescription = l10n.ironLockSurrenderDesc(widget.penaltyCoins);
    }

    return AlertDialog(
      title: Text(l10n.ironLockSurrenderTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              penaltyDescription,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                targetPhrase,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: context.textPrimary,
                  letterSpacing: 0.3,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phraseController,
              autocorrect: false,
              enableSuggestions: false,
              enableInteractiveSelection: false,
              maxLines: 1,
              style: TextStyle(color: context.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                hintText: l10n.ironLockInputHint,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (hasTyped) ...[
              const SizedBox(height: 6),
              Text(
                isMatched
                    ? l10n.ironLockPhraseMatched
                    : l10n.ironLockPhraseNotMatched,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: isMatched ? AppColors.success : AppColors.warning,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Divider(color: context.dividerColor),
            const SizedBox(height: 10),
            Text(
              l10n.ironLockUrgentTitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: context.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: _urgentSecondsLeft == null
                  ? OutlinedButton(
                      onPressed: _isUnlocking ? null : _startUrgentCountdown,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.textPrimary,
                        side: BorderSide(color: context.dividerColor),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.ironLockUrgentStartBtn,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : _urgentSecondsLeft! > 0
                      ? OutlinedButton(
                          onPressed: null,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            l10n.ironLockUrgentCountdown(_urgentSecondsLeft!),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: context.textMuted,
                            ),
                          ),
                        )
                      : FilledButton(
                          onPressed: _isUnlocking ? null : _unlockNow,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.error,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            l10n.ironLockUrgentUnlockNow,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUnlocking ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
          ),
          onPressed: (!isMatched || _isUnlocking) ? null : _unlockNow,
          child: Text(l10n.ironLockConfirmUnlock),
        ),
      ],
    );
  }
}
