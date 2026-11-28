import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../core/storage_service.dart';
import '../models/daily_log.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// HABITS NOTIFIER
// ═══════════════════════════════════════════════════════════════════════════════

class HabitsNotifier extends StateNotifier<List<Habit>> {
  static const _uuid = Uuid();
  static const _habitsSeededKey = 'habits_seeded';

  HabitsNotifier() : super([]) {
    _load();
  }

  void _load() {
    state = StorageService.loadHabits();
    final settingsBox = Hive.box('settings');
    final alreadySeeded = settingsBox.get(_habitsSeededKey) == true;
    if (state.isEmpty && !alreadySeeded) {
      _addDefaults();
    } else if (state.isNotEmpty && !alreadySeeded) {
      settingsBox.put(_habitsSeededKey, true);
    }
  }

  Future<void> _addDefaults() async {
    final defaults = [
      Habit(id: 'default_habit_1', name: 'Ertalab mashq', emoji: '🏋️', targetDays: 7),
      Habit(id: 'default_habit_2', name: "Kitob o'qish", emoji: '📚', targetDays: 7),
      Habit(id: 'default_habit_3', name: 'Meditatsiya', emoji: '🧘', targetDays: 7),
      Habit(id: 'default_habit_4', name: 'Suv ichish (8 stakan)', emoji: '💧', targetDays: 7),
      Habit(id: 'default_habit_5', name: "Erta uyg'onish", emoji: '⏰', targetDays: 5),
    ];
    state = defaults;
    await Hive.box('settings').put(_habitsSeededKey, true);
    for (final h in defaults) {
      await StorageService.saveHabit(h);
    }
  }

  Future<void> addHabit({
    required String name,
    String emoji = '✅',
    int targetDays = 7,
  }) async {
    final habit = Habit(
      id: _uuid.v4(),
      name: name,
      emoji: emoji,
      targetDays: targetDays,
    );
    state = [habit, ...state];
    await StorageService.saveHabit(habit);
  }

  Future<void> toggleHabitForDate(String id, DateTime date) async {
    final idx = state.indexWhere((h) => h.id == id);
    if (idx == -1) return;

    final habit = state[idx];
    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    if (habit.completedDates.contains(key)) {
      habit.completedDates.remove(key);
    } else {
      habit.completedDates.add(key);
    }

    state = [...state];
    await StorageService.saveHabit(habit);
  }

  // Eski nom saqlanishi uchun (backward compatibility)
  Future<void> toggleHabitToday(String id) => toggleHabitForDate(id, DateTime.now());

  Future<void> deleteHabit(String id) async {
    state = state.where((h) => h.id != id).toList();
    await StorageService.deleteHabit(id);
  }

  int get todayCompletedCount =>
      state.where((h) => h.isCompletedToday()).length;

  double get todayProgress {
    if (state.isEmpty) return 0;
    return todayCompletedCount / state.length;
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// DAILY LOG NOTIFIER
// ═══════════════════════════════════════════════════════════════════════════════

class DailyLogNotifier extends StateNotifier<DailyLog> {
  DailyLogNotifier() : super(StorageService.getDailyLog(DateTime.now()));

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  DailyLog _syncWithStats(DailyLog log) {
    final parsed = DateTime.tryParse(log.date);
    if (parsed == null) return log;
    final stat = StorageService.getStatForDate(parsed);
    final statPom = (stat['pomodoroCount'] as num?)?.toInt() ?? 0;
    final statMins = (stat['focusMinutes'] as num?)?.toInt() ?? 0;
    return DailyLog(
      date: log.date,
      journalEntry: log.journalEntry,
      mood: log.mood,
      completedHabits: log.completedHabits,
      pomodoroCount: math.max(log.pomodoroCount, statPom),
      focusMinutes: math.max(log.focusMinutes, statMins),
      dailyGoalNote: log.dailyGoalNote,
    );
  }

  void refreshIfToday() {
    if (state.date == _todayKey()) {
      state = StorageService.getDailyLog(DateTime.now());
    }
  }

  Future<void> updateJournal(String text) async {
    state = _syncWithStats(DailyLog(
      date: state.date,
      journalEntry: text,
      mood: state.mood,
      completedHabits: state.completedHabits,
      pomodoroCount: state.pomodoroCount,
      focusMinutes: state.focusMinutes,
      dailyGoalNote: state.dailyGoalNote,
    ));
    await StorageService.saveDailyLog(state);
  }

  Future<void> updateMood(int mood) async {
    state = _syncWithStats(DailyLog(
      date: state.date,
      journalEntry: state.journalEntry,
      mood: mood,
      completedHabits: state.completedHabits,
      pomodoroCount: state.pomodoroCount,
      focusMinutes: state.focusMinutes,
      dailyGoalNote: state.dailyGoalNote,
    ));
    await StorageService.saveDailyLog(state);
  }

  Future<void> updateGoalNote(String note) async {
    state = _syncWithStats(DailyLog(
      date: state.date,
      journalEntry: state.journalEntry,
      mood: state.mood,
      completedHabits: state.completedHabits,
      pomodoroCount: state.pomodoroCount,
      focusMinutes: state.focusMinutes,
      dailyGoalNote: note,
    ));
    await StorageService.saveDailyLog(state);
  }

  void loadForDate(DateTime date) {
    state = StorageService.getDailyLog(date);
  }
}

/// Bugungi asosiy maqsadni DailyScreen dagi sana tanlashidan mustaqil boshqaradi.
class TodayGoalNotifier extends StateNotifier<String> {
  TodayGoalNotifier()
      : super(StorageService.getDailyLog(DateTime.now()).dailyGoalNote ?? '');

  void refresh() {
    state = StorageService.getDailyLog(DateTime.now()).dailyGoalNote ?? '';
  }

  Future<void> setGoal(String note) async {
    final now = DateTime.now();
    final log = StorageService.getDailyLog(now);
    log.dailyGoalNote = note;
    await StorageService.saveDailyLog(log);
    state = note;
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════════

final habitsProvider =
    StateNotifierProvider<HabitsNotifier, List<Habit>>(
  (ref) => HabitsNotifier(),
);

final dailyLogProvider =
    StateNotifierProvider<DailyLogNotifier, DailyLog>(
  (ref) => DailyLogNotifier(),
);

final todayGoalProvider =
    StateNotifierProvider<TodayGoalNotifier, String>(
  (ref) => TodayGoalNotifier(),
);
