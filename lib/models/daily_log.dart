/// Kunlik kundalik va odatlar modeli.
/// Har kuni foydalanuvchi qanday ishlagan, kayfiyati, va odatlari saqlanadi.
class DailyLog {
  final String date; // yyyy-MM-dd
  String journalEntry;
  int mood; // 1-5 (1=yomon, 5=a'lo)
  List<String> completedHabits;
  int pomodoroCount;
  int focusMinutes;
  String? dailyGoalNote;

  DailyLog({
    required this.date,
    this.journalEntry = '',
    this.mood = 0,
    List<String>? completedHabits,
    this.pomodoroCount = 0,
    this.focusMinutes = 0,
    this.dailyGoalNote,
  }) : completedHabits = completedHabits ?? [];

  Map<String, dynamic> toMap() => {
        'date': date,
        'journalEntry': journalEntry,
        'mood': mood,
        'completedHabits': completedHabits,
        'pomodoroCount': pomodoroCount,
        'focusMinutes': focusMinutes,
        'dailyGoalNote': dailyGoalNote,
      };

  factory DailyLog.fromMap(Map<dynamic, dynamic> map) => DailyLog(
        date: (map['date'] as String?) ?? '',
        journalEntry: map['journalEntry'] as String? ?? '',
        mood: ((map['mood'] as num?)?.toInt() ?? 0).clamp(0, 5),
        completedHabits: (map['completedHabits'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        pomodoroCount: (map['pomodoroCount'] as num?)?.toInt() ?? 0,
        focusMinutes: (map['focusMinutes'] as num?)?.toInt() ?? 0,
        dailyGoalNote: map['dailyGoalNote'] as String?,
      );
}

/// Odatlar modeli
class Habit {
  final String id;
  String name;
  String emoji;
  int targetDays; // Haftada necha kun bajarilishi kerak
  List<String> completedDates; // yyyy-MM-dd formatida

  Habit({
    required this.id,
    required this.name,
    this.emoji = '✅',
    this.targetDays = 7,
    List<String>? completedDates,
  }) : completedDates = completedDates ?? [];

  bool isCompletedToday() {
    final today = DateTime.now();
    final key =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    return completedDates.contains(key);
  }

  bool isCompletedOnDate(DateTime date) {
    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return completedDates.contains(key);
  }

  int get currentStreak {
    if (completedDates.isEmpty) return 0;
    final dateSet = completedDates.toSet();
    int streak = 0;
    final now = DateTime.now();

    for (int i = 0; i < 365; i++) {
      final checkDate = DateTime(now.year, now.month, now.day - i);
      final key =
          '${checkDate.year}-${checkDate.month.toString().padLeft(2, '0')}-${checkDate.day.toString().padLeft(2, '0')}';
      if (dateSet.contains(key)) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }
    return streak;
  }

  int completedThisWeek() {
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    int count = 0;
    for (int i = 0; i < 7; i++) {
      final date = DateTime(weekStart.year, weekStart.month, weekStart.day + i);
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      if (completedDates.contains(key)) count++;
    }
    return count;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'targetDays': targetDays,
        'completedDates': completedDates,
      };

  factory Habit.fromMap(Map<dynamic, dynamic> map) => Habit(
        id: (map['id'] as String?) ?? '',
        name: (map['name'] as String?) ?? '',
        emoji: map['emoji'] as String? ?? '✅',
        targetDays: ((map['targetDays'] as num?)?.toInt() ?? 7).clamp(1, 7),
        completedDates: (map['completedDates'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
      );
}
