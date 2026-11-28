import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../core/constants.dart';
import '../core/storage_service.dart';
import '../models/task.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// TASK NOTIFIER
// ═══════════════════════════════════════════════════════════════════════════════

class TaskNotifier extends StateNotifier<List<Task>> {
  static const _uuid = Uuid();

  TaskNotifier() : super([]) {
    _load();
  }

  void _load() {
    state = StorageService.loadTasks();
  }

  Future<Task> addTask({
    required String name,
    TaskCategory category = TaskCategory.other,
    int estimatedPomodoros = 1,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
  }) async {
    final task = Task(
      id: _uuid.v4(),
      name: name,
      category: category,
      estimatedPomodoros: estimatedPomodoros,
      priority: priority,
      dueDate: dueDate,
    );
    state = [task, ...state];
    await StorageService.saveTask(task);
    return task;
  }

  Future<void> updateTask(Task task) async {
    state = [
      for (final t in state)
        if (t.id == task.id) task else t,
    ];
    await StorageService.saveTask(task);
  }

  Future<void> deleteTask(String id) async {
    state = state.where((t) => t.id != id).toList();
    await StorageService.deleteTask(id);
  }

  Future<bool> toggleComplete(String id) async {
    final idx = state.indexWhere((t) => t.id == id);
    if (idx == -1) return false;
    // ✅ copyWith ishlatish — mutable mutation emas
    final task = state[idx];
    final nextCompleted = !task.isCompleted;
    final newlyCounted = nextCompleted && !task.completionCounted;
    final now = DateTime.now();
    final updated = task.copyWith(
      isCompleted: nextCompleted,
      completedAt: nextCompleted ? now : null,
      clearCompletedAt: !nextCompleted,
      completionCounted: task.completionCounted || nextCompleted,
    );
    state = [
      for (final t in state)
        if (t.id == id) updated else t,
    ];
    await StorageService.saveTask(updated);
    return newlyCounted;
  }

  Future<bool> addPomodoroToTask(String id) async {
    final idx = state.indexWhere((t) => t.id == id);
    if (idx == -1) return false;
    final task = state[idx];
    final newCompleted = task.completedPomodoros + 1;
    final reachedGoal = newCompleted >= task.estimatedPomodoros;
    final nextCompleted = reachedGoal ? true : task.isCompleted;
    final newlyCounted = nextCompleted && !task.completionCounted;
    // ✅ copyWith ishlatish — mutable mutation emas
    final updated = task.copyWith(
      completedPomodoros: newCompleted,
      isCompleted: nextCompleted,
      completedAt: reachedGoal && task.completedAt == null
          ? DateTime.now()
          : task.completedAt,
      completionCounted: task.completionCounted || nextCompleted,
    );
    state = [
      for (final t in state)
        if (t.id == id) updated else t,
    ];
    await StorageService.saveTask(updated);
    return newlyCounted;
  }

  Future<void> reorderTasks(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) newIndex--;
    // ✅ State listini to'g'ridan-to'g'ri mutate qilmaslik
    final newList = List<Task>.from(state);
    final task = newList.removeAt(oldIndex);
    newList.insert(newIndex, task);
    state = newList;
    await StorageService.saveTasks(state);
  }

  // Faqat bajarilmagan vazifalar
  List<Task> get activeTasks =>
      state.where((t) => !t.isCompleted).toList();

  // Faqat bajarilgan vazifalar
  List<Task> get completedTasks =>
      state.where((t) => t.isCompleted).toList();

  Task? getTaskById(String id) {
    try {
      return state.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════════

final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>(
  (ref) => TaskNotifier(),
);
