import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../core/l10n.dart';
import '../providers/profile_provider.dart';
import '../providers/today_stats_provider.dart';

class AIFocusCoach extends ConsumerWidget {
  const AIFocusCoach({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final l10n = ref.watch(l10nProvider);
    final todayPomodoros = ref.watch(todayStatsProvider).pomodoroCount;

    String getMessage() {
      final hour = DateTime.now().hour;

      if (profile.currentStreak > 3 && todayPomodoros == 0) {
        return l10n.aiCoachStreak(profile.currentStreak);
      }

      if (todayPomodoros > 5) {
        return l10n.aiCoachGreatWork(todayPomodoros);
      }

      if (hour >= 5 && hour < 12) {
        if (todayPomodoros == 0) {
          return l10n.aiCoachMorningStart;
        } else {
          return l10n.aiCoachMorningProductive(todayPomodoros);
        }
      }

      if (hour >= 20) {
        if (todayPomodoros == 0) {
          return l10n.aiCoachEveningZero;
        } else {
          return l10n.aiCoachEveningDone;
        }
      }

      if (todayPomodoros == 0) {
        return l10n.aiCoachTimePassing;
      }

      return l10n.aiCoachKeepGoing;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.isDark
            ? AppColors.primary.withValues(alpha: 0.1)
            : AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.psychology_rounded,
                color: AppColors.primaryLight, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aiCoachTitle,
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  getMessage(),
                  style: TextStyle(
                    color: context.textPrimary,
                    fontSize: 14,
                    height: 1.4,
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
