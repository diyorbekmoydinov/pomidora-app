import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../providers/profile_provider.dart';

class AchievementsScreen extends ConsumerWidget {
  final bool embedded;

  const AchievementsScreen({super.key, this.embedded = false});

  int _getProgress(Achievement achievement, dynamic profile) {
    switch (achievement.type) {
      case AchievementType.totalPomodoros:
        return profile.totalPomodoros as int;
      case AchievementType.streak:
        return profile.effectiveStreak as int;
      case AchievementType.totalHours:
        return (profile.totalFocusMinutes as int) ~/ 60;
      case AchievementType.dailyPomodoros:
        return profile.bestDailyPomodoros as int;
      case AchievementType.tasksCompleted:
        return profile.totalTasksCompleted as int;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final l10n = ref.watch(l10nProvider);

    final unlockedIds = profile.unlockedAchievements.toSet();
    final totalUnlocked = unlockedIds.length;
    final totalCount = allAchievements.length;
    final coinsEarned = totalUnlocked * 10;

    // Ochilgan nishonlar birinchi, qolganlari progress bo'yicha tartiblanadi
    final sorted = [...allAchievements];
    sorted.sort((a, b) {
      final aUnlocked = unlockedIds.contains(a.id);
      final bUnlocked = unlockedIds.contains(b.id);
      if (aUnlocked && !bUnlocked) return -1;
      if (!aUnlocked && bUnlocked) return 1;
      final aProg = (_getProgress(a, profile) / a.requirement).clamp(0.0, 1.0);
      final bProg = (_getProgress(b, profile) / b.requirement).clamp(0.0, 1.0);
      return bProg.compareTo(aProg);
    });

    final content = CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        if (!embedded)
          SliverAppBar(
            backgroundColor: context.bg,
            surfaceTintColor: Colors.transparent,
            expandedHeight: 220,
            pinned: true,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: _HeaderSection(
                totalUnlocked: totalUnlocked,
                totalCount: totalCount,
                coinsEarned: coinsEarned,
                l10n: l10n,
              ),
            ),
            title: Text(
              l10n.awardsTitle,
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            centerTitle: true,
          )
        else
          SliverToBoxAdapter(
            child: _HeaderSection(
              totalUnlocked: totalUnlocked,
              totalCount: totalCount,
              coinsEarned: coinsEarned,
              l10n: l10n,
              compact: true,
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.16),
                    AppColors.warning.withValues(alpha: 0.08),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Text('🏆', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.awardsBanner,
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.awardsRewardTip,
                          style: TextStyle(
                            color: AppColors.warning,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.66,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final achievement = sorted[index];
                final isUnlocked = unlockedIds.contains(achievement.id);
                final current = _getProgress(achievement, profile);
                final progress =
                    (current / achievement.requirement).clamp(0.0, 1.0);

                return _AchievementCard(
                  achievement: achievement,
                  isUnlocked: isUnlocked,
                  current: current,
                  progress: progress,
                  l10n: l10n,
                );
              },
              childCount: sorted.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );

    if (embedded) return content;

    return Scaffold(
      backgroundColor: context.bg,
      body: content,
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final int totalUnlocked;
  final int totalCount;
  final int coinsEarned;
  final AppLocalizations l10n;
  final bool compact;

  const _HeaderSection({
    required this.totalUnlocked,
    required this.totalCount,
    required this.coinsEarned,
    required this.l10n,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 16 : 0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.warning.withValues(alpha: 0.14),
            context.bg,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!compact) const SizedBox(height: 44),
            Container(
              width: compact ? 64 : 72,
              height: compact ? 64 : 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.warning.withValues(alpha: 0.15),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warning.withValues(alpha: 0.28),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Center(
                child: Text('🏅', style: TextStyle(fontSize: compact ? 32 : 36)),
              ),
            ),
            const SizedBox(height: 10),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$totalUnlocked',
                    style: const TextStyle(
                      color: AppColors.warning,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                  TextSpan(
                    text: ' / $totalCount 🏅',
                    style: TextStyle(
                      color: context.textMuted,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🪙', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      l10n.awardsCoinsEarned(coinsEarned),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.warningLight,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;
  final int current;
  final double progress;
  final AppLocalizations l10n;

  const _AchievementCard({
    required this.achievement,
    required this.isUnlocked,
    required this.current,
    required this.progress,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: isUnlocked ? 1.0 : 0.65,
      child: Container(
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(18),
          border: isUnlocked
              ? Border.all(color: AppColors.warning, width: 1.8)
              : Border.all(color: context.dividerColor, width: 1),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: AppColors.warning.withValues(alpha: 0.3),
                    blurRadius: 14,
                    spreadRadius: 1,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isUnlocked
                      ? AppColors.warning.withValues(alpha: 0.15)
                      : context.textMuted.withValues(alpha: 0.08),
                ),
                child: Center(
                  child: Text(
                    achievement.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                achievement.getName(l10n),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isUnlocked ? AppColors.warning : context.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                achievement.getDescription(l10n),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.textMuted,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
              const Spacer(),
              if (isUnlocked)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    l10n.awardsUnlockedBadge,
                    style: const TextStyle(
                      color: AppColors.warning,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${(progress * 100).toInt()}%',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${current.clamp(0, achievement.requirement)}/${achievement.requirement}',
                          style: TextStyle(
                            color: context.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.12),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
