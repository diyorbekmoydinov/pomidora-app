import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../models/app_settings.dart';
import '../models/user_profile.dart';
import '../models/daily_log.dart';

/// Hive orqali lokal ma'lumotlar bazasi bilan ishlash xizmati.
/// SharedPreferences o'rniga Hive ishlatiladi — tezroq va murakkab
/// ma'lumot turlarini saqlash imkoniyati bor.
class StorageService {
  static const String _tasksBox = 'tasks';
  static const String _statsBox = 'stats';
  static const String _settingsBox = 'settings';
  static const String _profileBox = 'profile';
  static const String _dailyLogBox = 'daily_logs';
  static const String _habitsBox = 'habits';
  static const String _gameBox = 'game_scores';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(_tasksBox),
      Hive.openBox(_statsBox),
      Hive.openBox(_settingsBox),
      Hive.openBox(_profileBox),
      Hive.openBox(_dailyLogBox),
      Hive.openBox(_habitsBox),
      Hive.openBox(_gameBox),
    ]);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // VAZIFALAR (TASKS)
  // ═══════════════════════════════════════════════════════════════════════════

  static Box get _tasks => Hive.box(_tasksBox);

  static List<Task> loadTasks() {
    final tasks = <Task>[];
    for (final key in _tasks.keys) {
      try {
        final raw = _tasks.get(key);
        if (raw is Map) {
          tasks.add(Task.fromMap(raw));
        }
      } catch (e) {
        debugPrint('⚠️ StorageService: Vazifa yuklashda xato (key=$key): $e');
      }
    }
    // Eng yangi birinchi
    tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return tasks;
  }

  static Future<void> saveTask(Task task) async {
    await _tasks.put(task.id, task.toMap());
  }

  static Future<void> deleteTask(String id) async {
    await _tasks.delete(id);
  }

  static Future<void> saveTasks(List<Task> tasks) async {
    await _tasks.clear();
    for (final task in tasks) {
      await _tasks.put(task.id, task.toMap());
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STATISTIKA (DAILY STATS)
  // ═══════════════════════════════════════════════════════════════════════════

  static Box get _stats => Hive.box(_statsBox);

  static String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Bugungi kunning pomodoro sonini bir oshirish
  static Future<void> recordPomodoro({
    int focusMinutes = 25,
    String? categoryName,
  }) async {
    final now = DateTime.now();
    final key = _dateKey(now);
    final existing = _stats.get(key);
    final map = existing is Map
        ? Map<String, dynamic>.from(existing)
        : <String, dynamic>{};

    map['date'] = key;
    map['pomodoroCount'] = ((map['pomodoroCount'] as num?)?.toInt() ?? 0) + 1;
    map['focusMinutes'] =
        ((map['focusMinutes'] as num?)?.toInt() ?? 0) + focusMinutes;

    // Soatlik taqsimot (eng samarali soatni aniqlash uchun)
    final hourKey = now.hour.toString();
    final rawHourMap = map['hourlyCounts'];
    final hourMap = <String, int>{};
    if (rawHourMap is Map) {
      rawHourMap.forEach((k, v) {
        if (v is num) hourMap[k.toString()] = v.toInt();
      });
    }
    hourMap[hourKey] = (hourMap[hourKey] ?? 0) + 1;
    map['hourlyCounts'] = hourMap;

    // Kategoriya bo'yicha hisoblash (tilga bog'liq bo'lmasligi uchun enum nomi yoki nom saqlanadi)
    if (categoryName != null) {
      final rawCatMap = map['categoryMinutes'];
      final catMap = <String, int>{};
      if (rawCatMap is Map) {
        rawCatMap.forEach((k, v) {
          if (v is num) catMap[k.toString()] = v.toInt();
        });
      }
      catMap[categoryName] = (catMap[categoryName] ?? 0) + focusMinutes;
      map['categoryMinutes'] = catMap;
    }

    await _stats.put(key, map);

    // Kundalik (DailyLog) bilan pomodoro va fokus vaqtini sinxron saqlaymiz
    try {
      final log = getDailyLog(now);
      log.pomodoroCount = (map['pomodoroCount'] as num?)?.toInt() ?? 0;
      log.focusMinutes = (map['focusMinutes'] as num?)?.toInt() ?? 0;
      await saveDailyLog(log);
    } catch (_) {}
  }

  /// Berilgan sana uchun statistikani olish
  static Map<String, dynamic> getStatForDate(DateTime date) {
    final key = _dateKey(date);
    final data = _stats.get(key);
    if (data is! Map) {
      return {
        'date': key,
        'pomodoroCount': 0,
        'focusMinutes': 0,
        'categoryMinutes': <String, int>{},
      };
    }
    final res = Map<String, dynamic>.from(data);
    res['date'] = key;
    return res;
  }

  /// So'nggi N kunlik statistika
  static List<Map<String, dynamic>> getStatsForDays(int days) {
    final now = DateTime.now();
    final result = <Map<String, dynamic>>[];
    for (int i = days - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      result.add(getStatForDate(date));
    }
    return result;
  }

  /// Bugungi pomodoro soni
  static int getTodayPomodoros() {
    final stat = getStatForDate(DateTime.now());
    return (stat['pomodoroCount'] as num?)?.toInt() ?? 0;
  }

  /// Bugungi fokus daqiqalari
  static int getTodayMinutes() {
    final stat = getStatForDate(DateTime.now());
    return (stat['focusMinutes'] as num?)?.toInt() ?? 0;
  }

  /// So'nggi N kundagi soatlik taqsimot (0..23 soat -> pomodoro soni)
  static Map<int, int> getHourlyDistribution({int days = 30}) {
    final dist = <int, int>{};
    for (final stat in getStatsForDays(days)) {
      final raw = stat['hourlyCounts'];
      if (raw is Map) {
        raw.forEach((k, v) {
          final hour = int.tryParse(k.toString());
          if (hour != null && hour >= 0 && hour <= 23 && v is num) {
            dist[hour] = (dist[hour] ?? 0) + v.toInt();
          }
        });
      }
    }
    return dist;
  }

  /// So'nggi N kundagi hafta kunlari bo'yicha taqsimot (1=Du .. 7=Ya)
  static Map<int, int> getWeekdayDistribution({int days = 30}) {
    final now = DateTime.now();
    final dist = <int, int>{for (int d = 1; d <= 7; d++) d: 0};
    for (int i = 0; i < days; i++) {
      final date = DateTime(now.year, now.month, now.day - i);
      final stat = getStatForDate(date);
      final count = (stat['pomodoroCount'] as num?)?.toInt() ?? 0;
      dist[date.weekday] = (dist[date.weekday] ?? 0) + count;
    }
    return dist;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // SOZLAMALAR (SETTINGS)
  // ═══════════════════════════════════════════════════════════════════════════

  static Box get _settings => Hive.box(_settingsBox);

  static AppSettings loadSettings() {
    try {
      final raw = _settings.get('app_settings');
      if (raw is! Map) return AppSettings();
      return AppSettings.fromMap(raw);
    } catch (_) {
      return AppSettings();
    }
  }

  static Future<void> saveSettings(AppSettings settings) async {
    await _settings.put('app_settings', settings.toMap());
  }

  // ── ACTIVE TIMER STATE PERSISTENCE ──
  static Future<void> saveTimerSession({
    required DateTime endTime,
    required int totalDuration,
    required String modeName,
    String? activeTaskId,
    bool locked = false,
  }) async {
    await _settings.put('active_timer_session', {
      'endTime': endTime.millisecondsSinceEpoch,
      'totalDuration': totalDuration,
      'mode': modeName,
      'activeTaskId': activeTaskId,
      'locked': locked,
    });
  }

  static Map<String, dynamic>? loadTimerSession() {
    final data = _settings.get('active_timer_session');
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  static Future<void> clearTimerSession() async {
    await _settings.delete('active_timer_session');
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // PROFIL (USER PROFILE)
  // ═══════════════════════════════════════════════════════════════════════════

  static Box get _profile => Hive.box(_profileBox);

  static UserProfile loadProfile() {
    try {
      final raw = _profile.get('user_profile');
      if (raw is! Map) return UserProfile();
      return UserProfile.fromMap(raw);
    } catch (_) {
      return UserProfile();
    }
  }

  static Future<void> saveProfile(UserProfile profile) async {
    await _profile.put('user_profile', profile.toMap());
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // KUNLIK KUNDALIK (DAILY LOGS)
  // ═══════════════════════════════════════════════════════════════════════════

  static Box get _dailyLogs => Hive.box(_dailyLogBox);

  static DailyLog getDailyLog(DateTime date) {
    final key = _dateKey(date);
    final stat = getStatForDate(date);
    final statPom = (stat['pomodoroCount'] as num?)?.toInt() ?? 0;
    final statMins = (stat['focusMinutes'] as num?)?.toInt() ?? 0;

    final raw = _dailyLogs.get(key);
    if (raw is! Map) {
      return DailyLog(
        date: key,
        pomodoroCount: statPom,
        focusMinutes: statMins,
      );
    }
    try {
      final log = DailyLog.fromMap(raw);
      if (statPom > log.pomodoroCount || statMins > log.focusMinutes) {
        log.pomodoroCount = math.max(log.pomodoroCount, statPom);
        log.focusMinutes = math.max(log.focusMinutes, statMins);
      }
      return log;
    } catch (_) {
      return DailyLog(
        date: key,
        pomodoroCount: statPom,
        focusMinutes: statMins,
      );
    }
  }

  static Future<void> saveDailyLog(DailyLog log) async {
    await _dailyLogs.put(log.date, log.toMap());
  }

  static List<DailyLog> getDailyLogsForDays(int days) {
    final now = DateTime.now();
    final result = <DailyLog>[];
    for (int i = days - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      result.add(getDailyLog(date));
    }
    return result;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // ODATLAR (HABITS)
  // ═══════════════════════════════════════════════════════════════════════════

  static Box get _habits => Hive.box(_habitsBox);

  static List<Habit> loadHabits() {
    final habits = <Habit>[];
    for (final key in _habits.keys) {
      try {
        final raw = _habits.get(key);
        if (raw is Map) {
          habits.add(Habit.fromMap(raw));
        }
      } catch (e) {
        debugPrint('⚠️ StorageService: Odat yuklashda xato (key=$key): $e');
      }
    }
    return habits;
  }

  static Future<void> saveHabit(Habit habit) async {
    await _habits.put(habit.id, habit.toMap());
  }

  static Future<void> deleteHabit(String id) async {
    await _habits.delete(id);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // O'YIN NATIJALARI (GAME SCORES)
  // ═══════════════════════════════════════════════════════════════════════════

  static Box get _game => Hive.box(_gameBox);

  static Map<String, dynamic> getGameBestScores(String gameType) {
    final data = _game.get(gameType);
    if (data is! Map) return {};
    return Map<String, dynamic>.from(data);
  }

  static Future<void> saveGameScore(
      String gameType, Map<String, dynamic> scores) async {
    await _game.put(gameType, scores);
  }

  static int getTotalGamesPlayed() {
    int total = 0;
    for (final key in _game.keys) {
      final data = _game.get(key);
      if (data is Map) {
        total += (data['totalPlayed'] as num?)?.toInt() ?? 0;
      }
    }
    return total;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // MA'LUMOTLARNI TOZALASH
  // ═══════════════════════════════════════════════════════════════════════════

  static Future<void> clearAllData() async {
    await Future.wait([
      _tasks.clear(),
      _stats.clear(),
      _settings.clear(),
      _profile.clear(),
      _dailyLogs.clear(),
      _habits.clear(),
      _game.clear(),
    ]);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // BULUTLI SINXRONLASH (CLOUD SYNC) UCHUN EXPORT / MERGE IMPORT
  // ═══════════════════════════════════════════════════════════════════════════

  static Map<String, dynamic> exportAllData() {
    Map<String, dynamic> boxToMap(Box box) {
      final map = <String, dynamic>{};
      for (final key in box.keys) {
        // Aktiv taymer sessiyasini bulutga yozmaymiz (qurilmaga xos)
        if (box == _settings && key == 'active_timer_session') continue;
        map[key.toString()] = box.get(key);
      }
      return map;
    }

    return {
      _tasksBox: boxToMap(_tasks),
      _statsBox: boxToMap(_stats),
      _settingsBox: boxToMap(_settings),
      _profileBox: boxToMap(_profile),
      _dailyLogBox: boxToMap(_dailyLogs),
      _habitsBox: boxToMap(_habits),
      _gameBox: boxToMap(_game),
    };
  }

  /// Bulutdagi ma'lumotlarni lokal (masalan mehmon rejimidagi) ma'lumotlar bilan
  /// yo'qotishsiz birlashtirish (non-destructive merge).
  static Future<void> importAllData(Map<String, dynamic> data) async {
    // 1. Vazifalar va Odatlar: ID bo'yicha birlashtirish (mehmon ma'lumoti o'chib ketmaydi)
    final cloudTasks = data[_tasksBox];
    if (cloudTasks is Map) {
      for (final entry in cloudTasks.entries) {
        if (entry.value is Map) {
          await _tasks.put(entry.key.toString(), entry.value);
        }
      }
    }

    final cloudHabits = data[_habitsBox];
    if (cloudHabits is Map) {
      for (final entry in cloudHabits.entries) {
        final key = entry.key.toString();
        final existing = _habits.get(key);
        if (existing is Map && entry.value is Map) {
          final merged = Map<String, dynamic>.from(entry.value as Map);
          final datesA = (existing['completedDates'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];
          final datesB = (merged['completedDates'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];
          merged['completedDates'] = {...datesA, ...datesB}.toList();
          await _habits.put(key, merged);
        } else if (entry.value is Map) {
          await _habits.put(key, entry.value);
        }
      }
    }

    // 2. Kunlik statistika: har bir sana uchun eng katta ko'rsatkich + soatlik/kategoriya taqsimotni birlashtirish
    final cloudStats = data[_statsBox];
    if (cloudStats is Map) {
      for (final entry in cloudStats.entries) {
        final key = entry.key.toString();
        final cMap = entry.value is Map
            ? Map<String, dynamic>.from(entry.value as Map)
            : null;
        if (cMap == null) continue;
        final lRaw = _stats.get(key);
        if (lRaw is! Map) {
          await _stats.put(key, cMap);
        } else {
          final merged = Map<String, dynamic>.from(cMap);
          merged['pomodoroCount'] = math.max(
            (lRaw['pomodoroCount'] as num?)?.toInt() ?? 0,
            (cMap['pomodoroCount'] as num?)?.toInt() ?? 0,
          );
          merged['focusMinutes'] = math.max(
            (lRaw['focusMinutes'] as num?)?.toInt() ?? 0,
            (cMap['focusMinutes'] as num?)?.toInt() ?? 0,
          );
          merged['hourlyCounts'] = _mergeIntMaps(
            lRaw['hourlyCounts'],
            cMap['hourlyCounts'],
          );
          merged['categoryMinutes'] = _mergeIntMaps(
            lRaw['categoryMinutes'],
            cMap['categoryMinutes'],
          );
          await _stats.put(key, merged);
        }
      }
    }

    // 3. Kundalik (DailyLogs): barcha maydonlarni yo'qotishsiz birlashtirish
    final cloudLogs = data[_dailyLogBox];
    if (cloudLogs is Map) {
      for (final entry in cloudLogs.entries) {
        final key = entry.key.toString();
        final cMap = entry.value is Map
            ? Map<String, dynamic>.from(entry.value as Map)
            : null;
        if (cMap == null) continue;
        final lRaw = _dailyLogs.get(key);
        if (lRaw is! Map) {
          await _dailyLogs.put(key, cMap);
        } else {
          final lJournal = (lRaw['journalEntry'] as String? ?? '').trim();
          final cJournal = (cMap['journalEntry'] as String? ?? '').trim();
          cMap['journalEntry'] = cJournal.isNotEmpty ? cJournal : lJournal;
          cMap['dailyGoalNote'] = cMap['dailyGoalNote'] ?? lRaw['dailyGoalNote'];
          final lMood = (lRaw['mood'] as num?)?.toInt() ?? 0;
          final cMood = (cMap['mood'] as num?)?.toInt() ?? 0;
          cMap['mood'] = cMood > 0 ? cMood : lMood;
          cMap['pomodoroCount'] = math.max(
            (lRaw['pomodoroCount'] as num?)?.toInt() ?? 0,
            (cMap['pomodoroCount'] as num?)?.toInt() ?? 0,
          );
          cMap['focusMinutes'] = math.max(
            (lRaw['focusMinutes'] as num?)?.toInt() ?? 0,
            (cMap['focusMinutes'] as num?)?.toInt() ?? 0,
          );
          final hA = (lRaw['completedHabits'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];
          final hB = (cMap['completedHabits'] as List?)
                  ?.map((e) => e.toString())
                  .toList() ??
              [];
          cMap['completedHabits'] = {...hA, ...hB}.toList();
          await _dailyLogs.put(key, cMap);
        }
      }
    }

    // 4. O'yin natijalari: eng yaxshi rekordlarni saqlab qolish
    final cloudGames = data[_gameBox];
    if (cloudGames is Map) {
      for (final entry in cloudGames.entries) {
        final key = entry.key.toString();
        if (entry.value is! Map) continue;
        final cMap = Map<String, dynamic>.from(entry.value as Map);
        final lRaw = _game.get(key);
        if (lRaw is! Map) {
          await _game.put(key, cMap);
        } else {
          final merged = Map<String, dynamic>.from(cMap);
          merged['totalPlayed'] = math.max(
            (lRaw['totalPlayed'] as num?)?.toInt() ?? 0,
            (cMap['totalPlayed'] as num?)?.toInt() ?? 0,
          );
          if (lRaw.containsKey('bestScore') || cMap.containsKey('bestScore')) {
            merged['bestScore'] = math.max(
              (lRaw['bestScore'] as num?)?.toInt() ?? 0,
              (cMap['bestScore'] as num?)?.toInt() ?? 0,
            );
          }
          final lMoves = (lRaw['bestMoves'] as num?)?.toInt() ?? 0;
          final cMoves = (cMap['bestMoves'] as num?)?.toInt() ?? 0;
          if (lMoves > 0 && cMoves > 0) {
            merged['bestMoves'] = math.min(lMoves, cMoves);
          } else if (lMoves > 0 || cMoves > 0) {
            merged['bestMoves'] = lMoves > 0 ? lMoves : cMoves;
          }
          final lTime = (lRaw['bestTimeMs'] as num?)?.toInt() ?? 0;
          final cTime = (cMap['bestTimeMs'] as num?)?.toInt() ?? 0;
          if (lTime > 0 && cTime > 0) {
            merged['bestTimeMs'] = math.min(lTime, cTime);
          } else if (lTime > 0 || cTime > 0) {
            merged['bestTimeMs'] = lTime > 0 ? lTime : cTime;
          }
          await _game.put(key, merged);
        }
      }
    }

    // 5. Sozlamalar va Do'stlar ro'yxati (aktiv taymer sessiyasiga tegmasdan)
    final cloudSettings = data[_settingsBox];
    if (cloudSettings is Map) {
      if (cloudSettings['app_settings'] is Map) {
        await _settings.put('app_settings', cloudSettings['app_settings']);
      }
      final cloudCode = cloudSettings['my_friend_code'];
      if (cloudCode is String && cloudCode.isNotEmpty) {
        await _settings.put('my_friend_code', cloudCode);
      }
      final localFriends = (_settings.get('saved_friend_codes') as List?)
              ?.map((e) => e.toString().toUpperCase())
              .toList() ??
          [];
      final cloudFriends = (cloudSettings['saved_friend_codes'] as List?)
              ?.map((e) => e.toString().toUpperCase())
              .toList() ??
          [];
      final mergedFriends = {...localFriends, ...cloudFriends}.toList();
      if (mergedFriends.isNotEmpty) {
        await _settings.put('saved_friend_codes', mergedFriends);
      }
    }

    // 6. Profil: yutuqlar, tangalar va pomodorolarni yo'qotishsiz birlashtirish
    final cloudProfileBox = data[_profileBox];
    if (cloudProfileBox is Map && cloudProfileBox['user_profile'] is Map) {
      final localP = loadProfile();
      final cloudP =
          UserProfile.fromMap(cloudProfileBox['user_profile'] as Map);
      final mergedProfile = UserProfile(
        name: cloudP.name.isNotEmpty ? cloudP.name : localP.name,
        totalPomodoros: math.max(localP.totalPomodoros, cloudP.totalPomodoros),
        totalFocusMinutes:
            math.max(localP.totalFocusMinutes, cloudP.totalFocusMinutes),
        totalTasksCompleted:
            math.max(localP.totalTasksCompleted, cloudP.totalTasksCompleted),
        currentStreak: math.max(localP.currentStreak, cloudP.currentStreak),
        longestStreak: math.max(localP.longestStreak, cloudP.longestStreak),
        bestDailyPomodoros:
            math.max(localP.bestDailyPomodoros, cloudP.bestDailyPomodoros),
        lastActiveDate: localP.lastActiveDate != null &&
                cloudP.lastActiveDate != null
            ? (localP.lastActiveDate!.isAfter(cloudP.lastActiveDate!)
                ? localP.lastActiveDate
                : cloudP.lastActiveDate)
            : (cloudP.lastActiveDate ?? localP.lastActiveDate),
        unlockedAchievements: {
          ...localP.unlockedAchievements,
          ...cloudP.unlockedAchievements
        }.toList(),
        onboardingCompleted: true,
        isGuest: false,
        coins: math.max(localP.coins, cloudP.coins),
        ownedPlants: {...localP.ownedPlants, ...cloudP.ownedPlants}.toList(),
        selectedPlantId: cloudP.selectedPlantId != 'plant_1'
            ? cloudP.selectedPlantId
            : localP.selectedPlantId,
      );
      await saveProfile(mergedProfile);
    }
  }

  static Map<String, int> _mergeIntMaps(dynamic a, dynamic b) {
    final result = <String, int>{};
    if (a is Map) {
      a.forEach((k, v) {
        if (v is num) result[k.toString()] = v.toInt();
      });
    }
    if (b is Map) {
      b.forEach((k, v) {
        if (v is num) {
          final key = k.toString();
          result[key] = math.max(result[key] ?? 0, v.toInt());
        }
      });
    }
    return result;
  }
}
