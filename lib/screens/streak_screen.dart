import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/storage_service.dart';
import '../providers/profile_provider.dart';
import '../providers/today_stats_provider.dart';
import 'home_screen.dart';

class StreakScreen extends ConsumerStatefulWidget {
  final bool embedded;

  const StreakScreen({super.key, this.embedded = false});

  @override
  ConsumerState<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends ConsumerState<StreakScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  List<Map<String, dynamic>> _weekStats = [];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    if (ref.read(profileProvider).effectiveStreak > 0) {
      _pulseController.repeat(reverse: true);
    }
    _loadStats();
  }

  void _loadStats() {
    final stats = StorageService.getStatsForDays(7);
    if (mounted) {
      setState(() {
        _weekStats = stats;
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _motivationalMessage(int streak, AppLocalizations l10n) {
    if (streak == 0) return l10n.streakMsg0;
    if (streak <= 6) return l10n.streakMsg1to6;
    if (streak <= 13) return l10n.streakMsg7to13;
    if (streak <= 29) return l10n.streakMsg14to29;
    return l10n.streakMsg30Plus;
  }

  String _dayAbbrForDate(String dateStr, AppLocalizations l10n) {
    try {
      final date = DateTime.parse(dateStr);
      return l10n.shortDayNames[date.weekday - 1];
    } catch (_) {
      return '';
    }
  }

  void _goToTimer() {
    ref.read(homeTabIndexProvider.notifier).state = 0;
    if (!widget.embedded && Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(todayStatsProvider, (_, __) => _loadStats());
    ref.listen<int>(
      profileProvider.select((p) => p.effectiveStreak),
      (prev, next) {
        if (next > 0 && !_pulseController.isAnimating) {
          _pulseController.repeat(reverse: true);
        } else if (next <= 0 && _pulseController.isAnimating) {
          _pulseController.stop();
          _pulseController.reset();
        }
      },
    );
    final profile = ref.watch(profileProvider);
    final l10n = ref.watch(l10nProvider);
    final currentStreak = profile.effectiveStreak;
    final longestStreak = profile.longestStreak;
    final coins = profile.coins;

    final body = SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 6),

          // Olovli katta streak kartochkasi
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: currentStreak > 0 ? _pulseAnimation.value : 1.0,
                child: child,
              );
            },
            child: Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.deepOrange, Colors.orange],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepOrange.withValues(alpha: 0.42),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  Text(
                    '$currentStreak',
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.streakDaysSubtitle,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _motivationalMessage(currentStreak, l10n),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Statistika kartochkalari
          Row(
            children: [
              _StatCard(
                emoji: '🔥',
                label: l10n.streakCurrent,
                value: '$currentStreak ${l10n.statsDays}',
              ),
              const SizedBox(width: 10),
              _StatCard(
                emoji: '🏆',
                label: l10n.streakRecord,
                value: '$longestStreak ${l10n.statsDays}',
              ),
              const SizedBox(width: 10),
              _StatCard(
                emoji: '🪙',
                label: l10n.streakCoins,
                value: '$coins',
              ),
            ],
          ),

          const SizedBox(height: 22),

          // So'nggi 7 kun kalendari
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.08),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.streakLast7Days,
                  style: TextStyle(
                    color: context.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _weekStats.map((day) {
                    final pomodoros = (day['pomodoroCount'] as num?)?.toInt() ?? 0;
                    final dateStr = (day['date'] as String?) ?? '';
                    final hasPomodoro = pomodoros > 0;
                    return Expanded(
                      child: _DayCircle(
                        dayAbbr: _dayAbbrForDate(dateStr, l10n),
                        active: hasPomodoro,
                        count: pomodoros,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Eng uzun streak kartochkasi
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: context.cardElevated,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text('🏆', style: TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.statsLongestStreak,
                        style: TextStyle(
                          color: context.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$longestStreak ${l10n.statsDays}',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          if (currentStreak == 0) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _goToTimer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  shadowColor: AppColors.primary.withValues(alpha: 0.4),
                ),
                child: Text(
                  l10n.streakStartCta,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '🔥 ${l10n.statsStreak}',
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: body,
    );
  }
}

class _StatCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;

  const _StatCard({
    required this.emoji,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: context.textMuted,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCircle extends StatelessWidget {
  final String dayAbbr;
  final bool active;
  final int count;

  const _DayCircle({
    required this.dayAbbr,
    required this.active,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '$dayAbbr: $count 🍅',
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.success : context.cardElevated,
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: AppColors.success.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: active
                ? const Center(
                    child: Text(
                      '✓',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            dayAbbr,
            style: TextStyle(
              color: active ? AppColors.success : context.textMuted,
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
