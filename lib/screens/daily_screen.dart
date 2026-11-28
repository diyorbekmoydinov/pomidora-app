import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/storage_service.dart';
import '../core/sound_service.dart';
import '../providers/habits_provider.dart';
import '../providers/today_stats_provider.dart';
import '../widgets/glass_card.dart';
import 'breathe_screen.dart';
import 'games_screen.dart';
import '../widgets/ai_coach.dart';

class DailyScreen extends ConsumerStatefulWidget {
  const DailyScreen({super.key});

  @override
  ConsumerState<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends ConsumerState<DailyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(l10nProvider);
    final isImmersiveTab =
        _tabController.index == 2 || _tabController.index == 3;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isImmersiveTab) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.dailyTitle,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.dailySubtitle,
                    style: TextStyle(fontSize: 14, color: context.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: AIFocusCoach(),
            ),
            const SizedBox(height: 16),

            // Haftalik kun tanlash
            _buildWeekSelector(),
            const SizedBox(height: 16),
          ] else ...[
            const SizedBox(height: 16),
          ],

          // Tab bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.card,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicator: BoxDecoration(
                  gradient: AppColors.focusGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: context.textMuted,
                labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                tabs: [
                  Tab(text: '✅ ${l10n.dailyHabitsTab}'),
                  Tab(text: '📝 ${l10n.dailyNotesTab}'),
                  Tab(text: '🧘 ${l10n.navBreathe}'),
                  Tab(text: '🧠 ${l10n.dailyBrainTrainingTab}'),
                  Tab(text: '📊 ${l10n.dailyHistoryTab}'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _HabitsTab(date: _selectedDate),
                _JournalTab(date: _selectedDate),
                const BreatheScreen(),
                const GamesScreen(),
                const _HistoryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekSelector() {
    ref.watch(todayStatsProvider);
    final l10n = ref.watch(l10nProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekDays = List.generate(7, (i) {
      return DateTime(today.year, today.month, today.day - (6 - i));
    });
    if (_selectedDate.isBefore(weekDays.first) ||
        _selectedDate.isAfter(weekDays.last)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _selectedDate = today);
        ref.read(dailyLogProvider.notifier).loadForDate(today);
      });
    }
    final dayNames = l10n.shortDayNames;

    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: weekDays.length,
        itemBuilder: (context, index) {
          final date = weekDays[index];
          final isSelected = date.day == _selectedDate.day &&
              date.month == _selectedDate.month &&
              date.year == _selectedDate.year;
          final isToday = date == today;

          final stat = StorageService.getStatForDate(date);
          final pomCount = stat['pomodoroCount'] as int? ?? 0;

          return GestureDetector(
            onTap: () {
              AppHaptics.selection();
              setState(() => _selectedDate = date);
              ref.read(dailyLogProvider.notifier).loadForDate(date);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 52,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                gradient: isSelected ? AppColors.focusGradient : null,
                color: isSelected ? null : context.card,
                borderRadius: BorderRadius.circular(16),
                border: isToday && !isSelected
                    ? Border.all(color: AppColors.primary.withValues(alpha: 0.4))
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayNames[date.weekday - 1],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white70 : context.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : context.textPrimary,
                    ),
                  ),
                  if (pomCount > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '🍅$pomCount',
                      style: TextStyle(
                        fontSize: 9,
                        color: isSelected ? Colors.white70 : context.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// ODATLAR TAB
// ═══════════════════════════════════════════════════════════════════════════════

class _HabitsTab extends ConsumerWidget {
  final DateTime date;
  const _HabitsTab({required this.date});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(l10nProvider);
    final habits = ref.watch(habitsProvider);
    final habitsNotifier = ref.read(habitsProvider.notifier);
    final completedCount = habits.where((h) => h.isCompletedOnDate(date)).length;
    final progress = habits.isEmpty ? 0.0 : completedCount / habits.length;

    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    final dayStat = StorageService.getStatForDate(date);
    final pomCount = dayStat['pomodoroCount'] as int? ?? 0;
    final focusMins = dayStat['focusMinutes'] as int? ?? 0;
    final dateStr =
        '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isToday) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Text('📅', style: TextStyle(fontSize: 26)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.dailyResultsForDate(dateStr),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '🍅 $pomCount ${l10n.statsPomodoros} ($focusMins ${l10n.dailyMinutes}) · ✅ $completedCount/${habits.length}',
                          style: TextStyle(
                            fontSize: 13,
                            color: context.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Progress
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.success.withValues(alpha: 0.15),
                  AppColors.successLight.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.success.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('✅', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.dailyHabitsTab,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            '$completedCount/${habits.length} ${l10n.tasksFilterDone.toLowerCase()}',
                            style: TextStyle(
                              fontSize: 13,
                              color: context.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: context.card,
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.success),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Odatlar ro'yxati
          ...habits.map((habit) {
            final completed = habit.isCompletedOnDate(date);
            final streak = habit.currentStreak;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AnimatedPressButton(
                onTap: () {
                  AppHaptics.selection();
                  habitsNotifier.toggleHabitForDate(habit.id, date);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: completed
                        ? AppColors.success.withValues(alpha: 0.1)
                        : context.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: completed
                          ? AppColors.success.withValues(alpha: 0.3)
                          : context.dividerColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              completed ? AppColors.success : Colors.transparent,
                          border: Border.all(
                            color: completed
                                ? AppColors.success
                                : context.textMuted.withValues(alpha: 0.4),
                            width: 2,
                          ),
                        ),
                        child: completed
                            ? const Icon(Icons.check_rounded,
                                size: 16, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Text(habit.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.translateHabit(habit.name),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: context.textPrimary,
                                decoration: completed
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            if (streak > 0)
                              Text(
                                l10n.dailyStreak(streak),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.warningLight,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        '${habit.completedThisWeek()}/7',
                        style: TextStyle(
                          fontSize: 13,
                          color: context.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(l10n.dailyDeleteHabitTitle),
                              content: Text(l10n.dailyDeleteHabitConfirm(
                                  l10n.translateHabit(habit.name))),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text(l10n.cancel),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.error),
                                  onPressed: () {
                                    habitsNotifier.deleteHabit(habit.id);
                                    Navigator.pop(ctx);
                                  },
                                  child: Text(l10n.delete),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Icon(Icons.delete_outline,
                            color: context.textMuted.withValues(alpha: 0.5),
                            size: 20),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 16),

          Center(
            child: TextButton.icon(
              onPressed: () => _showAddHabitDialog(context, ref),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(l10n.dailyAddHabit),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddHabitDialog(BuildContext context, WidgetRef ref) {
    final l10n = ref.read(l10nProvider);
    final nameController = TextEditingController();
    String selectedEmoji = '✅';
    final emojis = [
      '✅',
      '🏋️',
      '📚',
      '🧘',
      '💧',
      '🏃',
      '✍️',
      '🎯',
      '💪',
      '🌅',
      '🍎',
      '😴'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.85,
          ),
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color:
                context.isDark ? AppColors.darkSurface : AppColors.lightSurface,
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
                l10n.dailyAddHabit,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                autofocus: true,
                style: TextStyle(color: context.textPrimary),
                decoration: InputDecoration(
                  hintText: '${l10n.tasksNameHint}...',
                  prefixIcon: const Icon(Icons.edit_rounded),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.dailyChooseEmoji,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: emojis.map((e) {
                  final selected = e == selectedEmoji;
                  return GestureDetector(
                    onTap: () => setSheetState(() => selectedEmoji = e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : context.card,
                        borderRadius: BorderRadius.circular(12),
                        border: selected
                            ? Border.all(
                                color: AppColors.primary.withValues(alpha: 0.5))
                            : null,
                      ),
                      child: Center(
                        child: Text(e, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;
                    ref.read(habitsProvider.notifier).addHabit(
                          name: name,
                          emoji: selectedEmoji,
                        );
                    Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.dailyAddHabit),
                ),
              ),
            ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 350), nameController.dispose);
    });
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// KUNDALIK TAB
// ═══════════════════════════════════════════════════════════════════════════════

class _JournalTab extends ConsumerStatefulWidget {
  final DateTime date;
  const _JournalTab({required this.date});

  @override
  ConsumerState<_JournalTab> createState() => _JournalTabState();
}

class _JournalTabState extends ConsumerState<_JournalTab> {
  late TextEditingController _journalInputController;
  late TextEditingController _goalController;

  @override
  void initState() {
    super.initState();
    final log = ref.read(dailyLogProvider);
    _journalInputController = TextEditingController();
    _goalController = TextEditingController(text: log.dailyGoalNote ?? '');
  }

  @override
  void didUpdateWidget(covariant _JournalTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) {
      final log = ref.read(dailyLogProvider);
      _goalController.text = log.dailyGoalNote ?? '';
    }
  }

  @override
  void dispose() {
    _journalInputController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(dailyLogProvider, (prev, next) {
      final nextGoal = next.dailyGoalNote ?? '';
      if (_goalController.text != nextGoal) {
        _goalController.text = nextGoal;
      }
    });
    final l10n = ref.watch(l10nProvider);
    final log = ref.watch(dailyLogProvider);
    final moodEmojis = ['😢', '😔', '😐', '🙂', '😊'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kayfiyat
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dailyMood,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(5, (i) {
                    final selected = log.mood == i + 1;
                    return GestureDetector(
                      onTap: () {
                        AppHaptics.selection();
                        ref.read(dailyLogProvider.notifier).updateMood(i + 1);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: selected
                              ? Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.4))
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            moodEmojis[i],
                            style: TextStyle(
                              fontSize: selected ? 28 : 22,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Bugungi maqsad
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🎯', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(
                      l10n.timerGoalTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _goalController,
                  style: TextStyle(color: context.textPrimary, fontSize: 14),
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: l10n.timerGoalHint,
                    hintStyle: TextStyle(color: context.textMuted),
                  ),
                  onChanged: (v) {
                    ref.read(dailyLogProvider.notifier).updateGoalNote(v);
                    final now = DateTime.now();
                    if (widget.date.year == now.year &&
                        widget.date.month == now.month &&
                        widget.date.day == now.day) {
                      ref.read(todayGoalProvider.notifier).refresh();
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Kundalik yozish
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('📝', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(
                      l10n.dailySummary,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Eski yozuvlar tarixi
                if (log.journalEntry.trim().isNotEmpty) ...[
                  ...log.journalEntry.split('||').map((entry) {
                    if (entry.trim().isEmpty) return const SizedBox.shrink();
                    final sepIdx = entry.indexOf('::');
                    final time = sepIdx != -1 ? entry.substring(0, sepIdx) : '';
                    final text =
                        sepIdx != -1 ? entry.substring(sepIdx + 2) : entry;
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.isDark
                            ? Colors.white.withValues(alpha: 0.03)
                            : Colors.black.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: context.isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.black.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (time.isNotEmpty)
                                Text(
                                  time,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: context.textMuted,
                                  ),
                                ),
                              GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: Text(l10n.dailyDeleteNoteTitle),
                                      content:
                                          Text(l10n.dailyDeleteNoteConfirm),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx),
                                          child: Text(l10n.cancel),
                                        ),
                                        FilledButton(
                                          style: FilledButton.styleFrom(
                                              backgroundColor: AppColors.error),
                                          onPressed: () {
                                            final entries = log.journalEntry
                                                .split('||')
                                                .where(
                                                    (e) => e.trim().isNotEmpty)
                                                .toList();
                                            entries.remove(entry);
                                            ref
                                                .read(dailyLogProvider.notifier)
                                                .updateJournal(
                                                    entries.join('||'));
                                            Navigator.pop(ctx);
                                          },
                                          child: Text(l10n.delete),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: Icon(Icons.delete_outline,
                                    size: 16,
                                    color: context.textMuted
                                        .withValues(alpha: 0.5)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            text.trim(),
                            style: TextStyle(
                              fontSize: 14,
                              color: context.textPrimary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  Divider(color: context.textMuted.withValues(alpha: 0.2)),
                  const SizedBox(height: 12),
                ],

                // Yangi yozuv qo'shish
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _journalInputController,
                        style:
                            TextStyle(color: context.textPrimary, fontSize: 14),
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: l10n.dailyCurrentThoughts,
                          hintStyle: TextStyle(color: context.textMuted),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        final rawText = _journalInputController.text
                            .trim()
                            .replaceAll('||', ' | ');
                        if (rawText.isEmpty) return;

                        final now = DateTime.now();
                        final timeStr =
                            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
                        final newEntry = '$timeStr::$rawText';

                        final current = log.journalEntry;
                        final updated =
                            current.isEmpty ? newEntry : '$current||$newEntry';

                        ref
                            .read(dailyLogProvider.notifier)
                            .updateJournal(updated);
                        _journalInputController.clear();
                        FocusScope.of(context).unfocus();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Tanlangan kun statistikasi
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.1),
                  AppColors.primaryLight.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                _MiniStat(
                  emoji: '🍅',
                  label: l10n.dailyPomodorosTab,
                  value: '${log.pomodoroCount}',
                ),
                Container(
                  height: 40,
                  width: 1,
                  color: context.dividerColor,
                ),
                _MiniStat(
                  emoji: '⏱️',
                  label: l10n.dailyMinutes,
                  value: '${log.focusMinutes}',
                ),
                Container(
                  height: 40,
                  width: 1,
                  color: context.dividerColor,
                ),
                _MiniStat(
                  emoji: '📝',
                  label: l10n.dailyMood,
                  value: log.mood > 0
                      ? moodEmojis[(log.mood.clamp(1, 5)) - 1]
                      : '—',
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _MiniStat extends ConsumerWidget {
  final String emoji, label, value;
  const _MiniStat({
    required this.emoji,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: context.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// TARIX TAB — 14 kunlik tarix
// ═══════════════════════════════════════════════════════════════════════════════

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab();

  String _cleanJournalPreview(String raw) {
    return raw
        .split('||')
        .map((e) {
          final idx = e.indexOf('::');
          return idx != -1 ? e.substring(idx + 2).trim() : e.trim();
        })
        .where((s) => s.isNotEmpty)
        .join(' • ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(todayStatsProvider);
    ref.watch(dailyLogProvider);
    final l10n = ref.watch(l10nProvider);

    const int totalDays = 14;
    final stats = StorageService.getStatsForDays(totalDays);
    final logs = StorageService.getDailyLogsForDays(totalDays);
    final moodEmojis = ['😢', '😔', '😐', '🙂', '😊'];

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: totalDays,
      itemBuilder: (context, index) {
        final revIndex = (totalDays - 1) - index;
        final date = DateTime.now().subtract(Duration(days: index));
        final stat = stats[revIndex];
        final log = logs[revIndex];
        final pomCount = stat['pomodoroCount'] as int? ?? 0;
        final focusMins = stat['focusMinutes'] as int? ?? 0;
        final isToday = index == 0;
        final dayShort = l10n.shortDayNames[date.weekday - 1];
        final preview = _cleanJournalPreview(log.journalEntry);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isToday
                ? AppColors.primary.withValues(alpha: 0.08)
                : context.card,
            borderRadius: BorderRadius.circular(16),
            border: isToday
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
                : Border.all(
                    color: context.dividerColor.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                child: Column(
                  children: [
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color:
                            isToday ? AppColors.primary : context.textPrimary,
                      ),
                    ),
                    Text(
                      isToday ? l10n.dailyToday : dayShort,
                      style: TextStyle(
                        fontSize: 11,
                        color: isToday ? AppColors.primary : context.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Text(
                log.mood > 0 && log.mood <= moodEmojis.length
                    ? moodEmojis[log.mood - 1]
                    : '—',
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🍅 $pomCount ${l10n.statsPomodoros} · $focusMins ${l10n.dailyMinutes}',
                      style: TextStyle(
                        fontSize: 13,
                        color: context.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (preview.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        preview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
