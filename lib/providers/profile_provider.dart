import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/storage_service.dart';
import '../models/user_profile.dart';
import '../models/virtual_plant.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// PROFILE NOTIFIER
// ═══════════════════════════════════════════════════════════════════════════════

class ProfileNotifier extends StateNotifier<UserProfile> {
  ProfileNotifier() : super(StorageService.loadProfile());

  Future<void> _save() async {
    await StorageService.saveProfile(state);
  }

  Future<void> setName(String name) async {
    state = state.copyWith(name: name);
    await _save();
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    await _save();
  }

  Future<void> setGuestMode() async {
    state = state.copyWith(onboardingCompleted: true, isGuest: true);
    await _save();
  }

  Future<void> clearGuestMode() async {
    state = state.copyWith(isGuest: false);
    await _save();
  }

  /// Pomodoro bajarilgandan keyin chaqiriladi
  Future<List<Achievement>> recordPomodoro({
    int focusMinutes = 25,
    int bonusCoins = 0,
  }) async {
    // ✅ Faqat profil statistikasini yangilash
    // StorageService.recordPomodoro timer_screen da chaqiriladi (categoryName bilan)
    final newPomodoros = state.totalPomodoros + 1;
    final newMinutes = state.totalFocusMinutes + focusMinutes;
    final newCoins = state.coins + focusMinutes + bonusCoins;

    // Streak hisoblash
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    int newStreak = state.currentStreak;
    int newLongest = state.longestStreak;
    DateTime? newLastActive = state.lastActiveDate;

    if (newLastActive == null) {
      newStreak = 1;
      newLongest = math.max(1, newLongest);
      newLastActive = today;
    } else {
      final lastDate =
          DateTime(newLastActive.year, newLastActive.month, newLastActive.day);
      final diff = today.difference(lastDate).inDays;
      if (diff == 0) {
        if (newStreak <= 0) {
          newStreak = 1;
          newLongest = math.max(newStreak, newLongest);
        }
      } else if (diff == 1) {
        newStreak++;
        newLongest = math.max(newStreak, newLongest);
        newLastActive = today;
      } else if (diff > 1) {
        newStreak = 1;
        newLongest = math.max(1, newLongest);
        newLastActive = today;
      }
    }

    // bestDailyPomodoros: StorageService dan o'qish (u allaqachon yangilangan)
    final todayCount = StorageService.getTodayPomodoros();
    final newBest =
        todayCount > state.bestDailyPomodoros ? todayCount : state.bestDailyPomodoros;

    state = state.copyWith(
      totalPomodoros: newPomodoros,
      totalFocusMinutes: newMinutes,
      coins: newCoins,
      currentStreak: newStreak,
      longestStreak: newLongest,
      lastActiveDate: newLastActive,
      bestDailyPomodoros: newBest,
    );

    // Yangi yutuqlarni tekshirish (+10 tanga har bir yangi nishon uchun)
    final newAchievements = _checkNewAchievements();
    if (newAchievements.isNotEmpty) {
      state = state.copyWith(
        unlockedAchievements: [
          ...state.unlockedAchievements,
          ...newAchievements.map((a) => a.id),
        ],
        coins: state.coins + newAchievements.length * 10,
      );
    }
    await _save();
    return newAchievements;
  }

  /// Vazifa bajarilganda
  Future<List<Achievement>> recordTaskCompletion() async {
    state = state.copyWith(
      totalTasksCompleted: state.totalTasksCompleted + 1,
    );
    final newAchievements = _checkNewAchievements();
    if (newAchievements.isNotEmpty) {
      state = state.copyWith(
        unlockedAchievements: [
          ...state.unlockedAchievements,
          ...newAchievements.map((a) => a.id),
        ],
        coins: state.coins + newAchievements.length * 10,
      );
    }
    await _save();
    return newAchievements;
  }

  List<Achievement> _checkNewAchievements() {
    final newlyUnlocked = <Achievement>[];

    for (final achievement in allAchievements) {
      if (state.hasAchievement(achievement.id)) continue;

      bool earned = false;
      switch (achievement.type) {
        case AchievementType.totalPomodoros:
          earned = state.totalPomodoros >= achievement.requirement;
          break;
        case AchievementType.streak:
          earned = state.effectiveStreak >= achievement.requirement;
          break;
        case AchievementType.totalHours:
          earned = state.totalFocusHours >= achievement.requirement;
          break;
        case AchievementType.dailyPomodoros:
          earned = state.bestDailyPomodoros >= achievement.requirement;
          break;
        case AchievementType.tasksCompleted:
          earned = state.totalTasksCompleted >= achievement.requirement;
          break;
      }

      if (earned) {
        newlyUnlocked.add(achievement);
      }
    }

    return newlyUnlocked;
  }

  /// Ma'lumotlarni tozalash
  Future<void> resetProfile({bool preserveGuest = true}) async {
    state = UserProfile(
      onboardingCompleted: true,
      name: state.name,
      isGuest: preserveGuest ? state.isGuest : false,
    );
    await _save();
  }

  /// "Temir intizom" rejimidan favqulodda chiqish jarimasi.
  /// Haqiqatda yechilgan tangalar sonini qaytaradi (tanga 0 dan pastga tushmaydi).
  Future<int> applyLockPenalty(int penalty) async {
    final deducted = penalty > state.coins ? state.coins : penalty;
    state = state.copyWith(coins: state.coins - deducted);
    await _save();
    return deducted;
  }

  // ── Helpers ──

  UserLevel get currentLevel => getLevelForPomodoros(state.totalPomodoros);
  UserLevel? get nextLevel => getNextLevel(state.totalPomodoros);
  double get levelProgress => getLevelProgress(state.totalPomodoros);

  // ── Virtual Bog' (Gamification 2.0) ──

  Future<bool> buyPlant(String plantId) async {
    if (state.ownedPlants.contains(plantId)) return true;

    final idx = allVirtualPlants.indexWhere((p) => p.id == plantId);
    if (idx == -1) return false;
    final plant = allVirtualPlants[idx];
    if (currentLevel.level >= plant.requiredLevel &&
        state.coins >= plant.price &&
        state.effectiveStreak >= plant.requiredStreak) {
      final updatedPlants = [...state.ownedPlants, plantId];
      state = state.copyWith(
        coins: state.coins - plant.price,
        ownedPlants: updatedPlants,
        selectedPlantId: plantId,
      );
      await _save();
      return true;
    }
    return false;
  }

  Future<void> selectPlant(String plantId) async {
    if (state.ownedPlants.contains(plantId)) {
      state = state.copyWith(selectedPlantId: plantId);
      await _save();
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════════

final profileProvider =
    StateNotifierProvider<ProfileNotifier, UserProfile>(
  (ref) => ProfileNotifier(),
);
