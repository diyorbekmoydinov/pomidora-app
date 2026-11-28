import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/constants.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/storage_service.dart';
import '../models/user_profile.dart';
import '../providers/profile_provider.dart';
import '../providers/today_stats_provider.dart';
import '../widgets/stats_components.dart';
import 'streak_screen.dart';
import 'achievements_screen.dart';
import 'leaderboard_screen.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  List<Map<String, dynamic>> _weekStats = [];
  List<Map<String, dynamic>> _monthStats = [];
  List<Map<String, dynamic>> _yearStats = [];
  Map<int, int> _hourlyDist = {};
  Map<int, int> _weekdayDist = {};
  bool _showMonthlyBar = false;
  int _todayPomodoros = 0;
  int _todayMinutes = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() {
    _weekStats = StorageService.getStatsForDays(7);
    _monthStats = StorageService.getStatsForDays(30);
    _yearStats = StorageService.getStatsForDays(365);
    _hourlyDist = StorageService.getHourlyDistribution(days: 30);
    _weekdayDist = StorageService.getWeekdayDistribution(days: 30);
    _todayPomodoros = StorageService.getTodayPomodoros();
    _todayMinutes = StorageService.getTodayMinutes();
    if (mounted) setState(() {});
  }

  String _resolveCategoryLabel(String rawKey, AppLocalizations l10n) {
    for (final cat in TaskCategory.values) {
      if (cat.name == rawKey) {
        return cat.getLabel(l10n);
      }
    }
    return rawKey;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(todayStatsProvider, (_, __) => _loadStats());
    final l10n = ref.watch(l10nProvider);
    final profile = ref.watch(profileProvider);
    final currentLevel = getLevelForPomodoros(profile.totalPomodoros);
    final nextLevel = getNextLevel(profile.totalPomodoros);
    final levelProgress = getLevelProgress(profile.totalPomodoros);

    final weekTotal = _weekStats.fold<int>(
        0, (s, d) => s + (d['pomodoroCount'] as int? ?? 0));
    final weekMinutes =
        _weekStats.fold<int>(0, (s, d) => s + (d['focusMinutes'] as int? ?? 0));

    return DefaultTabController(
      length: 4,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.statsTitle,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.statsSubtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      final text = '''
🍅 Pomidora — ${l10n.statsTitle}:
• ${l10n.statsTotal}: ${profile.totalPomodoros} 🍅 (${profile.totalFocusMinutes} ${l10n.dailyMinutes})
• ${l10n.statsTotalTasks}: ${profile.totalTasksCompleted}
• ${l10n.statsStreak}: ${profile.effectiveStreak} ${l10n.statsDays}
• ${l10n.statsLongestStreak}: ${profile.longestStreak} ${l10n.statsDays}
• ${l10n.statsTodayPomodoros}: $_todayPomodoros 🍅
''';
                      await Clipboard.setData(ClipboardData(text: text));

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.statsCopied),
                            backgroundColor: AppColors.success,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    },
                    icon: Icon(Icons.copy_rounded, color: context.textPrimary),
                    tooltip: l10n.statsTitle,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Container(
                height: 46,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.cardElevated,
                  borderRadius: BorderRadius.circular(23),
                  border: Border.all(
                      color: context.accent.withValues(alpha: 0.14)),
                ),
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  indicator: BoxDecoration(
                    color: context.accent,
                    borderRadius: BorderRadius.circular(19),
                    boxShadow: [
                      BoxShadow(
                        color: context.accent.withValues(alpha: 0.28),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: context.textMuted,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 11.5),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  tabs: [
                    Tab(text: '📊 ${l10n.statsTabOverview}'),
                    Tab(text: '🔥 ${l10n.statsTabStreak}'),
                    Tab(text: '🏅 ${l10n.statsTabAwards}'),
                    Tab(text: '🏆 ${l10n.statsTabLeaderboard}'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  Builder(
                    builder: (tabCtx) => RefreshIndicator(
                      onRefresh: () async => _loadStats(),
                      color: AppColors.primary,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLevelCard(currentLevel, nextLevel,
                                levelProgress, profile),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: SummaryCard(
                                    emoji: '🍅',
                                    label: l10n.statsTodayPomodoros,
                                    value: '$_todayPomodoros',
                                    sub: '$_todayMinutes ${l10n.settingsMinutes}',
                                    gradient: AppColors.focusGradient,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: SummaryCard(
                                    emoji: '📊',
                                    label: l10n.statsWeekPomodoros,
                                    value: '$weekTotal',
                                    sub: '$weekMinutes ${l10n.settingsMinutes}',
                                    gradient: AppColors.shortBreakGradient,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => DefaultTabController.of(tabCtx)
                                        .animateTo(1),
                                    child: SummaryCard(
                                      emoji: '🔥',
                                      label: l10n.statsStreak,
                                      value: '${profile.effectiveStreak}',
                                      sub:
                                          '${l10n.statsLongestStreak}: ${profile.longestStreak}',
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.warning,
                                          AppColors.warningLight
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: SummaryCard(
                                    emoji: '⏱️',
                                    label: l10n.statsTotalHours,
                                    value:
                                        '${profile.totalFocusHours.toStringAsFixed(1)} ${l10n.settingsHoursShort}',
                                    sub:
                                        '${profile.totalPomodoros} ${l10n.statsPomodoros}',
                                    gradient: AppColors.longBreakGradient,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _buildWeeklyChart(),
                            const SizedBox(height: 24),
                            _buildProductivityInsightsCard(),
                            const SizedBox(height: 24),
                            _buildMonthlyHeatmap(),
                            const SizedBox(height: 24),
                            _buildPieChart(),
                            const SizedBox(height: 24),
                            _buildAIInsights(),
                            const SizedBox(height: 24),
                            GestureDetector(
                              onTap: () =>
                                  DefaultTabController.of(tabCtx).animateTo(2),
                              child: _buildAchievements(profile),
                            ),
                            const SizedBox(height: 24),
                            _buildRecords(profile),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const StreakScreen(embedded: true),
                  const AchievementsScreen(embedded: true),
                  const LeaderboardScreen(embedded: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(
      UserLevel current, UserLevel? next, double progress, UserProfile profile) {
    final l10n = ref.watch(l10nProvider);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.15),
            AppColors.primaryLight.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(current.emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.levelNames[current.level - 1]} · ${l10n.statsLevel} ${current.level}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    if (next != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${l10n.onboardingNext}: ${next.emoji} ${l10n.levelNames[next.level - 1]} (${next.minPomodoros} 🍅)',
                        style: TextStyle(
                          fontSize: 13,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: context.card,
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${profile.totalPomodoros} 🍅',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${next.minPomodoros} 🍅',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    final l10n = ref.watch(l10nProvider);
    final dayNames = l10n.shortDayNames;
    final dataList = _showMonthlyBar ? _monthStats : _weekStats;

    final double rawMax = dataList
        .map((d) => (d['pomodoroCount'] as num? ?? 0).toDouble())
        .fold<double>(0, (a, b) => a > b ? a : b);
    final double maxY = rawMax <= 4 ? 4.0 : (rawMax * 1.2).ceilToDouble();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.accent.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.statsActivityChart,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: context.cardElevated,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildBarRangeBtn(
                      label: l10n.statsBarWeekly,
                      selected: !_showMonthlyBar,
                      onTap: () => setState(() => _showMonthlyBar = false),
                    ),
                    _buildBarRangeBtn(
                      label: l10n.statsBarMonthly,
                      selected: _showMonthlyBar,
                      onTap: () => setState(() => _showMonthlyBar = true),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 190,
            child: BarChart(
              BarChartData(
                minY: 0,
                maxY: maxY,
                alignment: BarChartAlignment.spaceAround,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => context.cardElevated,
                    tooltipRoundedRadius: 10,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final idx = group.x;
                      final dateStr = idx >= 0 && idx < dataList.length
                          ? (dataList[idx]['date'] as String? ?? '')
                          : '';
                      final count = rod.toY.toInt();
                      return BarTooltipItem(
                        '$dateStr\n$count 🍅',
                        TextStyle(
                          color: context.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= dataList.length) {
                          return const SizedBox.shrink();
                        }
                        if (_showMonthlyBar) {
                          if (idx % 5 != 0 && idx != dataList.length - 1) {
                            return const SizedBox.shrink();
                          }
                          final parsed = DateTime.tryParse(
                              dataList[idx]['date'] as String? ?? '');
                          final d = parsed ??
                              DateTime.now().subtract(
                                  Duration(days: dataList.length - 1 - idx));
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '${d.day}',
                              style: TextStyle(
                                color: context.textMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        final daysAgo = dataList.length - 1 - idx;
                        final parsed = DateTime.tryParse(
                            dataList[idx]['date'] as String? ?? '');
                        final date = parsed ??
                            DateTime.now().subtract(Duration(days: daysAgo));
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            dayNames[date.weekday - 1],
                            style: TextStyle(
                              color: daysAgo == 0
                                  ? context.accent
                                  : context.textMuted,
                              fontSize: 12,
                              fontWeight: daysAgo == 0
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: context.dividerColor.withValues(alpha: 0.14),
                      strokeWidth: 1,
                      dashArray: [5, 5],
                    );
                  },
                ),
                barGroups: List.generate(dataList.length, (i) {
                  final count =
                      (dataList[i]['pomodoroCount'] as int? ?? 0).toDouble();
                  final isToday = i == dataList.length - 1;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: count,
                        width: _showMonthlyBar ? 5.5 : 22,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                        gradient: count > 0
                            ? context.accentGradient
                            : LinearGradient(
                                colors: [
                                  context.cardElevated,
                                  context.cardElevated,
                                ],
                              ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY,
                          color: isToday
                              ? context.accent.withValues(alpha: 0.08)
                              : context.cardElevated.withValues(alpha: 0.35),
                        ),
                      ),
                    ],
                  );
                }),
              ),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarRangeBtn({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? context.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : context.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildProductivityInsightsCard() {
    final l10n = ref.watch(l10nProvider);

    int bestDay = 1;
    int bestDayCount = 0;
    _weekdayDist.forEach((day, count) {
      if (count > bestDayCount) {
        bestDayCount = count;
        bestDay = day;
      }
    });

    int bestHour = -1;
    int bestHourCount = 0;
    _hourlyDist.forEach((hour, count) {
      if (count > bestHourCount) {
        bestHourCount = count;
        bestHour = hour;
      }
    });

    final weekTotal = _weekStats.fold<int>(
        0, (s, d) => s + (d['pomodoroCount'] as int? ?? 0));
    final dailyAvg = (weekTotal / 7.0).toStringAsFixed(1);

    final bestDayText = bestDayCount > 0
        ? '${l10n.fullDayNames[bestDay - 1]} ($bestDayCount 🍅)'
        : l10n.statsNoHourlyDataYet;
    final bestHourText = bestHour >= 0
        ? '${bestHour.toString().padLeft(2, '0')}:00 – ${((bestHour + 1) % 24).toString().padLeft(2, '0')}:00 ($bestHourCount 🍅)'
        : l10n.statsNoHourlyDataYet;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.accent.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.statsProductivityTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          RecordRow(
            emoji: '🏆',
            label: l10n.statsBestWeekday,
            value: bestDayText,
          ),
          RecordRow(
            emoji: '⏰',
            label: l10n.statsBestHour,
            value: bestHourText,
          ),
          RecordRow(
            emoji: '📊',
            label: l10n.statsDailyAvg,
            value: '$dailyAvg 🍅',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyHeatmap() {
    final l10n = ref.watch(l10nProvider);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.statsAnnualActivity} (GitHub)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          GitHubHeatmap(stats: _yearStats),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(l10n.statsLess,
                  style: TextStyle(fontSize: 11, color: context.textMuted)),
              const SizedBox(width: 6),
              ...List.generate(5, (i) {
                final alpha = [0.08, 0.2, 0.4, 0.65, 0.9][i];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: i == 0
                        ? context.cardElevated
                        : AppColors.success.withValues(alpha: alpha),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
              const SizedBox(width: 6),
              Text(l10n.statsMore,
                  style: TextStyle(fontSize: 11, color: context.textMuted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart() {
    final l10n = ref.watch(l10nProvider);
    final Map<String, int> categoryMins = {};
    for (final day in _weekStats) {
      final cats = day['categoryMinutes'] as Map<dynamic, dynamic>? ?? {};
      cats.forEach((k, v) {
        final label = _resolveCategoryLabel(k.toString(), l10n);
        final value = (v as num).toInt();
        categoryMins[label] = (categoryMins[label] ?? 0) + value;
      });
    }

    if (categoryMins.isEmpty) {
      return const SizedBox.shrink();
    }

    final totalMins = categoryMins.values.fold<int>(0, (a, b) => a + b);
    if (totalMins <= 0) return const SizedBox.shrink();

    final sortedCats = categoryMins.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final colors = [
      AppColors.primary,
      AppColors.shortBreakStart,
      AppColors.longBreakStart,
      AppColors.warning,
      AppColors.success,
      AppColors.categoryStudy,
      AppColors.categoryCreative,
      AppColors.categoryOther,
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📊 ${l10n.tasksCategory} (${l10n.statsWeekly.toLowerCase()})',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 24,
                      sections: sortedCats.asMap().entries.map((e) {
                        final i = e.key;
                        final entry = e.value;
                        final color = colors[i % colors.length];
                        final pct = (entry.value / totalMins) * 100;
                        return PieChartSectionData(
                          color: color,
                          value: pct,
                          title: '${pct.toStringAsFixed(0)}%',
                          radius: 28,
                          titleStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: sortedCats.asMap().entries.map((e) {
                        final i = e.key;
                        final entry = e.value;
                        final color = colors[i % colors.length];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: TextStyle(
                                    color: context.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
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

  Widget _buildAIInsights() {
    final l10n = ref.watch(l10nProvider);
    final weekTotal = _weekStats.fold<int>(
        0, (s, d) => s + (d['pomodoroCount'] as int? ?? 0));
    final monthTotal = _monthStats.fold<int>(
        0, (s, d) => s + (d['pomodoroCount'] as int? ?? 0));

    String insight;
    String emoji;
    Color color;

    if (weekTotal > 20) {
      insight = l10n.statsAIInsightGreat;
      emoji = '🚀';
      color = AppColors.success;
    } else if (weekTotal > 5) {
      insight = l10n.statsAIInsightGood;
      emoji = '💡';
      color = AppColors.shortBreakStart;
    } else if (monthTotal == 0) {
      insight = l10n.statsAIInsightStart;
      emoji = '🌱';
      color = AppColors.primary;
    } else {
      insight = l10n.statsAIInsightPotential;
      emoji = '🎯';
      color = AppColors.warning;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.statsAIAssessment,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  insight,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.textMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievements(UserProfile profile) {
    final l10n = ref.watch(l10nProvider);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🏆 ${l10n.statsAchievements}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              Text(
                '${profile.unlockedAchievements.length}/${allAchievements.length}',
                style: TextStyle(
                  fontSize: 14,
                  color: context.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: allAchievements.map((a) {
              final unlocked = profile.hasAchievement(a.id);
              return Tooltip(
                message:
                    '${a.getName(l10n)}: ${a.getDescription(l10n)}',
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? AppColors.warning.withValues(alpha: 0.15)
                        : context.cardElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: unlocked
                          ? AppColors.warning.withValues(alpha: 0.4)
                          : Colors.transparent,
                    ),
                    boxShadow: unlocked
                        ? [
                            BoxShadow(
                              color: AppColors.warning.withValues(alpha: 0.2),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      unlocked ? a.emoji : '🔒',
                      style: TextStyle(
                        fontSize: unlocked ? 26 : 20,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRecords(UserProfile profile) {
    final l10n = ref.watch(l10nProvider);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📈 ${l10n.statsPersonalRecords}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          RecordRow(
            emoji: '⚡',
            label: l10n.statsMostPomodorosDay,
            value: '${profile.bestDailyPomodoros} 🍅',
          ),
          RecordRow(
            emoji: '🔥',
            label: l10n.statsLongestStreak,
            value: '${profile.longestStreak} ${l10n.statsDays}',
          ),
          RecordRow(
            emoji: '✅',
            label: l10n.statsTotalTasks,
            value: '${profile.totalTasksCompleted}',
          ),
          RecordRow(
            emoji: '⏱️',
            label: l10n.statsTotalFocus,
            value:
                '${profile.totalFocusHours.toStringAsFixed(1)} ${l10n.statsHours}',
            isLast: true,
          ),
        ],
      ),
    );
  }
}
