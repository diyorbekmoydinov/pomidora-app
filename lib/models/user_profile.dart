class UserProfile {
  String name;
  int totalPomodoros;
  int totalFocusMinutes;
  int totalTasksCompleted;
  int currentStreak;
  int longestStreak;
  int bestDailyPomodoros;
  DateTime? lastActiveDate;
  List<String> unlockedAchievements;
  bool onboardingCompleted;
  bool isGuest;

  // ── Gamification 2.0 (Virtual Bog') ──
  int coins;
  List<String> ownedPlants;
  String selectedPlantId;

  UserProfile({
    this.name = '',
    this.totalPomodoros = 0,
    this.totalFocusMinutes = 0,
    this.totalTasksCompleted = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.bestDailyPomodoros = 0,
    this.lastActiveDate,
    List<String>? unlockedAchievements,
    this.onboardingCompleted = false,
    this.isGuest = false,
    this.coins = 0,
    List<String>? ownedPlants,
    this.selectedPlantId = 'plant_1',
  })  : unlockedAchievements = unlockedAchievements ?? [],
        ownedPlants = ownedPlants ?? ['plant_1'];

  double get totalFocusHours => totalFocusMinutes / 60.0;

  /// Oxirgi faollik sanasi bugun yoki kecha bo'lmasa streak 0 deb hisoblanadi
  int get effectiveStreak {
    if (currentStreak <= 0 || lastActiveDate == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last = DateTime(
      lastActiveDate!.year,
      lastActiveDate!.month,
      lastActiveDate!.day,
    );
    final diff = today.difference(last).inDays;
    if (diff > 1) return 0;
    return currentStreak;
  }

  bool hasAchievement(String id) => unlockedAchievements.contains(id);

  void unlockAchievement(String id) {
    if (!unlockedAchievements.contains(id)) {
      unlockedAchievements.add(id);
    }
  }

  void updateStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastActiveDate == null) {
      currentStreak = 1;
      longestStreak = 1;
      lastActiveDate = today;
      return;
    }

    final lastDate = DateTime(
      lastActiveDate!.year,
      lastActiveDate!.month,
      lastActiveDate!.day,
    );

    final diff = today.difference(lastDate).inDays;

    if (diff <= 0) {
      // Bugun allaqachon faol yoki qurilma vaqti orqaga surilgan
      return;
    } else if (diff == 1) {
      // Ketma-ket kun
      currentStreak++;
    } else {
      // Streak uzildi
      currentStreak = 1;
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }

    lastActiveDate = today;
  }

  // ── JSON Serialization ──

  Map<String, dynamic> toMap() => {
        'name': name,
        'totalPomodoros': totalPomodoros,
        'totalFocusMinutes': totalFocusMinutes,
        'totalTasksCompleted': totalTasksCompleted,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'bestDailyPomodoros': bestDailyPomodoros,
        'lastActiveDate': lastActiveDate?.toIso8601String(),
        'unlockedAchievements': unlockedAchievements,
        'onboardingCompleted': onboardingCompleted,
        'isGuest': isGuest,
        'coins': coins,
        'ownedPlants': ownedPlants,
        'selectedPlantId': selectedPlantId,
      };

  factory UserProfile.fromMap(Map<dynamic, dynamic> map) {
    final ownedRaw = (map['ownedPlants'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        ['plant_1'];
    return UserProfile(
      name: map['name'] as String? ?? '',
      totalPomodoros: (map['totalPomodoros'] as num?)?.toInt() ?? 0,
      totalFocusMinutes: (map['totalFocusMinutes'] as num?)?.toInt() ?? 0,
      totalTasksCompleted: (map['totalTasksCompleted'] as num?)?.toInt() ?? 0,
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      longestStreak: (map['longestStreak'] as num?)?.toInt() ?? 0,
      bestDailyPomodoros: (map['bestDailyPomodoros'] as num?)?.toInt() ?? 0,
      lastActiveDate: map['lastActiveDate'] is String
          ? DateTime.tryParse(map['lastActiveDate'] as String)
          : null,
      unlockedAchievements: (map['unlockedAchievements'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      onboardingCompleted: map['onboardingCompleted'] as bool? ?? false,
      isGuest: map['isGuest'] as bool? ?? false,
      coins: (map['coins'] as num?)?.toInt() ?? 0,
      ownedPlants: ownedRaw.isEmpty ? ['plant_1'] : ownedRaw,
      selectedPlantId: map['selectedPlantId'] as String? ?? 'plant_1',
    );
  }

  UserProfile copyWith({
    String? name,
    int? totalPomodoros,
    int? totalFocusMinutes,
    int? totalTasksCompleted,
    int? currentStreak,
    int? longestStreak,
    int? bestDailyPomodoros,
    DateTime? lastActiveDate,
    List<String>? unlockedAchievements,
    bool? onboardingCompleted,
    bool? isGuest,
    int? coins,
    List<String>? ownedPlants,
    String? selectedPlantId,
  }) =>
      UserProfile(
        name: name ?? this.name,
        totalPomodoros: totalPomodoros ?? this.totalPomodoros,
        totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
        totalTasksCompleted:
            totalTasksCompleted ?? this.totalTasksCompleted,
        currentStreak: currentStreak ?? this.currentStreak,
        longestStreak: longestStreak ?? this.longestStreak,
        bestDailyPomodoros: bestDailyPomodoros ?? this.bestDailyPomodoros,
        lastActiveDate: lastActiveDate ?? this.lastActiveDate,
        unlockedAchievements:
            unlockedAchievements ?? List.from(this.unlockedAchievements),
        onboardingCompleted:
            onboardingCompleted ?? this.onboardingCompleted,
        isGuest: isGuest ?? this.isGuest,
        coins: coins ?? this.coins,
        ownedPlants: ownedPlants ?? List.from(this.ownedPlants),
        selectedPlantId: selectedPlantId ?? this.selectedPlantId,
      );
}
