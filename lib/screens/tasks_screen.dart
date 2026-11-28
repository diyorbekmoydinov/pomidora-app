import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/sound_service.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_card.dart';
import 'home_screen.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  TaskCategory? _selectedCategory;
  bool _sortPriorityFirst = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Task> _filterAndSort(List<Task> source) {
    final filtered = _selectedCategory == null
        ? List<Task>.from(source)
        : source.where((t) => t.category == _selectedCategory).toList();
    if (_sortPriorityFirst) {
      filtered.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(l10nProvider);
    final tasks = ref.watch(taskProvider);
    final activeAll = tasks.where((t) => !t.isCompleted).toList();
    final completedAll = tasks.where((t) => t.isCompleted).toList();
    final activeTasks = _filterAndSort(activeAll);
    final completedTasks = _filterAndSort(completedAll);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tasksTitle,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${activeAll.length} ${l10n.tasksFilterActive.toLowerCase()} · ${completedAll.length} ${l10n.tasksFilterDone.toLowerCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: context.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedPressButton(
                  onTap: () => _showTaskSheet(context),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: context.accentGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: context.accent.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 28),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Kategoriya filtri va ustunlik tartibi
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                _buildFilterChip(
                  label: '✨ ${l10n.tasksFilterAll}',
                  selected: _selectedCategory == null,
                  color: context.accent,
                  onTap: () => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: '🔥 ${l10n.tasksSortPriority}',
                  selected: _sortPriorityFirst,
                  color: AppColors.error,
                  onTap: () =>
                      setState(() => _sortPriorityFirst = !_sortPriorityFirst),
                ),
                const SizedBox(width: 8),
                ...TaskCategory.values.map((cat) {
                  final count =
                      activeAll.where((t) => t.category == cat).length;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildFilterChip(
                      label: count > 0
                          ? '${cat.emoji} ${cat.getLabel(l10n)} ($count)'
                          : '${cat.emoji} ${cat.getLabel(l10n)}',
                      selected: _selectedCategory == cat,
                      color: cat.color,
                      onTap: () => setState(() {
                        _selectedCategory =
                            _selectedCategory == cat ? null : cat;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 12),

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
                indicator: BoxDecoration(
                  gradient: context.accentGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: context.textMuted,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                tabs: [
                  Tab(text: '${l10n.tasksFilterActive} (${activeTasks.length})'),
                  Tab(text: '${l10n.tasksFilterDone} (${completedTasks.length})'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                activeTasks.isEmpty
                    ? _buildEmptyState(
                        '📋',
                        l10n.tasksEmpty.split('\n').first,
                        l10n.tasksEmpty.split('\n').last,
                      )
                    : _buildTaskList(activeTasks, isActive: true),
                completedTasks.isEmpty
                    ? _buildEmptyState(
                        '✅',
                        l10n.tasksFilterDone,
                        l10n.tasksEmpty.split('\n').last,
                      )
                    : _buildTaskList(completedTasks, isActive: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        AppHaptics.selection();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.18) : context.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : context.dividerColor,
            width: selected ? 1.4 : 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? color : context.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String emoji, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: context.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks, {required bool isActive}) {
    final l10n = ref.watch(l10nProvider);
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Dismissible(
            key: ValueKey(task.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) {
              if (ref.read(timerProvider).activeTaskId == task.id) {
                ref.read(timerProvider.notifier).setActiveTask(null);
              }
              ref.read(taskProvider.notifier).deleteTask(task.id);
            },
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.delete_rounded,
                  color: AppColors.error, size: 28),
            ),
            child: _TaskCard(
              task: task,
              isActive: isActive,
              onTapCard: isActive
                  ? () => _showTaskSheet(context, existingTask: task)
                  : null,
              onToggle: () async {
                AppHaptics.medium();
                final newlyCounted =
                    await ref.read(taskProvider.notifier).toggleComplete(task.id);
                if (newlyCounted) {
                  await ref.read(profileProvider.notifier).recordTaskCompletion();
                }
              },
              onStartTimer: isActive
                  ? () {
                      final timerNotifier = ref.read(timerProvider.notifier);
                      final timerState = ref.read(timerProvider);
                      final settings = ref.read(settingsProvider);
                      if (timerState.isLocked && timerState.isRunning) return;
                      if (timerState.mode != TimerMode.focus) {
                        timerNotifier.setMode(TimerMode.focus);
                      }
                      timerNotifier.setActiveTask(task.id);
                      if (!ref.read(timerProvider).isRunning) {
                        timerNotifier.start(locked: settings.ironLockEnabled);
                      }
                      // Taymer tabiga darhol o'tkazish
                      ref.read(homeTabIndexProvider.notifier).state = 0;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.tasksStartedToast(task.name)),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  : null,
              onDelete: !isActive
                  ? () {
                      if (ref.read(timerProvider).activeTaskId == task.id) {
                        ref.read(timerProvider.notifier).setActiveTask(null);
                      }
                      ref.read(taskProvider.notifier).deleteTask(task.id);
                    }
                  : null,
            ),
          ),
        );
      },
    );
  }

  void _showTaskSheet(BuildContext context, {Task? existingTask}) {
    final isEditing = existingTask != null;
    final nameController =
        TextEditingController(text: existingTask?.name ?? '');
    TaskCategory selectedCategory =
        existingTask?.category ?? TaskCategory.other;
    TaskPriority selectedPriority =
        existingTask?.priority ?? TaskPriority.medium;
    DateTime? selectedDate = existingTask?.dueDate;
    int estimatedPomodoros = existingTask?.estimatedPomodoros ?? 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final l10n = ref.watch(l10nProvider);
          return SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                color: context.isDark
                    ? AppColors.darkSurface
                    : AppColors.lightSurface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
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
                    isEditing ? l10n.tasksEdit : l10n.tasksAdd,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: nameController,
                    autofocus: !isEditing,
                    style: TextStyle(color: context.textPrimary),
                    decoration: InputDecoration(
                      hintText: l10n.tasksNameHint,
                      prefixIcon: const Icon(Icons.edit_rounded),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    l10n.tasksCategory,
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
                    children: TaskCategory.values.map((cat) {
                      final selected = cat == selectedCategory;
                      return GestureDetector(
                        onTap: () =>
                            setSheetState(() => selectedCategory = cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? cat.color.withValues(alpha: 0.2)
                                : context.card,
                            borderRadius: BorderRadius.circular(12),
                            border: selected
                                ? Border.all(
                                    color: cat.color.withValues(alpha: 0.5))
                                : Border.all(color: Colors.transparent),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(cat.emoji,
                                  style: const TextStyle(fontSize: 16)),
                              const SizedBox(width: 6),
                              Text(
                                cat.getLabel(l10n),
                                style: TextStyle(
                                  color: selected
                                      ? cat.color
                                      : context.textMuted,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    l10n.tasksPriorityLabel,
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
                    children: TaskPriority.values.map((p) {
                      final selected = p == selectedPriority;
                      return GestureDetector(
                        onTap: () => setSheetState(() => selectedPriority = p),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? p.color.withValues(alpha: 0.2)
                                : context.card,
                            borderRadius: BorderRadius.circular(12),
                            border: selected
                                ? Border.all(
                                    color: p.color.withValues(alpha: 0.5))
                                : Border.all(color: Colors.transparent),
                          ),
                          child: Text(
                            p.getLabel(l10n),
                            style: TextStyle(
                              color: selected ? p.color : context.textMuted,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    l10n.tasksDueDateOptional,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () async {
                      final now = DateTime.now();
                      final initial = selectedDate != null &&
                              selectedDate!.isAfter(now)
                          ? selectedDate!
                          : now;
                      final date = await showDatePicker(
                        context: context,
                        initialDate: initial,
                        firstDate: DateTime(now.year, now.month, now.day),
                        lastDate: now.add(const Duration(days: 365 * 5)),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: context.isDark
                                  ? const ColorScheme.dark(
                                      primary: AppColors.primary)
                                  : const ColorScheme.light(
                                      primary: AppColors.primary),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (date != null) {
                        setSheetState(() => selectedDate = date);
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: context.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectedDate != null
                              ? AppColors.primary.withValues(alpha: 0.5)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 20,
                            color: selectedDate != null
                                ? AppColors.primary
                                : context.textMuted,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            selectedDate != null
                                ? '${selectedDate!.day.toString().padLeft(2, '0')}.${selectedDate!.month.toString().padLeft(2, '0')}.${selectedDate!.year}'
                                : l10n.tasksSelectDueDate,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: selectedDate != null
                                  ? context.textPrimary
                                  : context.textMuted,
                            ),
                          ),
                          if (selectedDate != null) ...[
                            const Spacer(),
                            GestureDetector(
                              onTap: () =>
                                  setSheetState(() => selectedDate = null),
                              child:
                                  const Icon(Icons.close_rounded, size: 20),
                            ),
                          ]
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.tasksEstimate,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: context.textSecondary,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (estimatedPomodoros > 1) {
                            setSheetState(() => estimatedPomodoros--);
                          }
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: context.card,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.remove_rounded,
                              color: context.textMuted, size: 20),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          '$estimatedPomodoros',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (estimatedPomodoros < 20) {
                            setSheetState(() => estimatedPomodoros++);
                          }
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: context.card,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.add_rounded,
                              color: context.textMuted, size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;
                        if (isEditing) {
                          final latestTask = ref
                                  .read(taskProvider.notifier)
                                  .getTaskById(existingTask.id) ??
                              existingTask;
                          final updated = latestTask.copyWith(
                            name: name,
                            category: selectedCategory,
                            estimatedPomodoros: estimatedPomodoros,
                            priority: selectedPriority,
                            dueDate: selectedDate,
                            clearDueDate: selectedDate == null,
                          );
                          ref.read(taskProvider.notifier).updateTask(updated);
                        } else {
                          ref.read(taskProvider.notifier).addTask(
                                name: name,
                                category: selectedCategory,
                                estimatedPomodoros: estimatedPomodoros,
                                priority: selectedPriority,
                                dueDate: selectedDate,
                              );
                        }
                        Navigator.pop(ctx);
                      },
                      icon: Icon(
                          isEditing ? Icons.check_rounded : Icons.add_rounded),
                      label: Text(isEditing ? l10n.save : l10n.tasksAdd),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 350), nameController.dispose);
    });
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// TASK CARD WIDGET
// ═══════════════════════════════════════════════════════════════════════════════

class _TaskCard extends ConsumerWidget {
  final Task task;
  final bool isActive;
  final VoidCallback onToggle;
  final VoidCallback? onTapCard;
  final VoidCallback? onStartTimer;
  final VoidCallback? onDelete;

  const _TaskCard({
    required this.task,
    required this.isActive,
    required this.onToggle,
    this.onTapCard,
    this.onStartTimer,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(l10nProvider);
    final catColor = task.category.color;

    return GestureDetector(
      onTap: onTapCard,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: catColor.withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isActive && task.priority == TaskPriority.high) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.tasksHighPriorityBadge,
                  style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 10,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
            Row(
              children: [
                GestureDetector(
                  onTap: onToggle,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: task.isCompleted
                          ? AppColors.success
                          : Colors.transparent,
                      border: Border.all(
                        color: task.isCompleted
                            ? AppColors.success
                            : context.textMuted.withValues(alpha: 0.4),
                        width: 2,
                      ),
                    ),
                    child: task.isCompleted
                        ? const Icon(Icons.check_rounded,
                            size: 16, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: context.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: catColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(task.category.emoji,
                                    style: const TextStyle(fontSize: 11)),
                                const SizedBox(width: 4),
                                Text(
                                  task.category.getLabel(l10n),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: catColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '🍅 ${task.completedPomodoros}/${task.estimatedPomodoros}',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (isActive && task.priority != TaskPriority.medium)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color:
                                    task.priority.color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                task.priority.getLabel(l10n),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: task.priority.color,
                                ),
                              ),
                            ),
                          if (task.dueDate != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_today_rounded,
                                    size: 10, color: context.textMuted),
                                const SizedBox(width: 3),
                                Text(
                                  '${task.dueDate!.day.toString().padLeft(2, '0')}.${task.dueDate!.month.toString().padLeft(2, '0')}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: context.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (isActive && onStartTimer != null)
                  GestureDetector(
                    onTap: onStartTimer,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppColors.focusGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                if (!isActive && onDelete != null)
                  GestureDetector(
                    onTap: onDelete,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                        size: 22,
                      ),
                    ),
                  ),
              ],
            ),

            if (isActive && task.estimatedPomodoros > 1) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: task.progress,
                  minHeight: 4,
                  backgroundColor: context.cardElevated,
                  valueColor: AlwaysStoppedAnimation(catColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
