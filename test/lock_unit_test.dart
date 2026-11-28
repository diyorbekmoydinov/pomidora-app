import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:pomodoro_flutter/core/constants.dart';
import 'package:pomodoro_flutter/core/l10n.dart';
import 'package:pomodoro_flutter/core/storage_service.dart';
import 'package:pomodoro_flutter/models/app_settings.dart';
import 'package:pomodoro_flutter/models/user_profile.dart';
import 'package:pomodoro_flutter/providers/profile_provider.dart';
import 'package:pomodoro_flutter/providers/task_provider.dart';
import 'package:pomodoro_flutter/providers/timer_provider.dart';
import 'package:pomodoro_flutter/services/leaderboard_service.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('pomidora_lock_test_');
    Hive.init(tempDir.path);
    await Future.wait([
      Hive.openBox('tasks'),
      Hive.openBox('stats'),
      Hive.openBox('settings'),
      Hive.openBox('profile'),
      Hive.openBox('daily_logs'),
      Hive.openBox('habits'),
      Hive.openBox('game_scores'),
    ]);
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('applyLockPenalty caps deduction at available coins (0, 10, 50)', () async {
    await StorageService.saveProfile(
      UserProfile(onboardingCompleted: true, isGuest: true, coins: 0),
    );
    final zeroNotifier = ProfileNotifier();
    expect(await zeroNotifier.applyLockPenalty(30), 0);
    expect(zeroNotifier.state.coins, 0);

    await StorageService.saveProfile(
      UserProfile(onboardingCompleted: true, isGuest: true, coins: 10),
    );
    final tenNotifier = ProfileNotifier();
    expect(await tenNotifier.applyLockPenalty(30), 10);
    expect(tenNotifier.state.coins, 0);

    await StorageService.saveProfile(
      UserProfile(onboardingCompleted: true, isGuest: true, coins: 50),
    );
    final fiftyNotifier = ProfileNotifier();
    expect(await fiftyNotifier.applyLockPenalty(30), 30);
    expect(fiftyNotifier.state.coins, 20);
  });

  test('TimerNotifier.emergencyUnlockAndStop clears lock state and saved session',
      () async {
    await StorageService.clearTimerSession();
    final timerNotifier = TimerNotifier();
    timerNotifier.start(locked: true);

    expect(timerNotifier.state.isLocked, true);
    expect(timerNotifier.state.isRunning, true);
    expect(StorageService.loadTimerSession()?['locked'], true);

    await Future<void>.delayed(const Duration(milliseconds: 20));
    await timerNotifier.emergencyUnlockAndStop();

    expect(timerNotifier.state.isLocked, false);
    expect(timerNotifier.state.isRunning, false);
    expect(StorageService.loadTimerSession(), isNull);

    timerNotifier.dispose();
  });

  test('Localization surrender phrases exist and are short across all 3 languages',
      () {
    for (final lang in AppLanguage.values) {
      final l10n = AppLocalizations(lang);
      expect(l10n.ironLockPhrase.isNotEmpty, true);
      expect(l10n.ironLockPhrase.length, lessThanOrEqualTo(20));
      expect(l10n.ironLockSurrenderNoCoins.isNotEmpty, true);
      expect(l10n.ironLockSurrenderPartialCoins(12).contains('12'), true);
      expect(l10n.ironLockUrgentCountdown(7).contains('7'), true);
    }
  });

  test('TaskNotifier.toggleComplete counts completion once and clears completedAt',
      () async {
    await Hive.box('tasks').clear();
    final taskNotifier = TaskNotifier();
    final task = await taskNotifier.addTask(name: 'Test task');

    final firstCounted = await taskNotifier.toggleComplete(task.id);
    expect(firstCounted, true);
    expect(taskNotifier.getTaskById(task.id)?.isCompleted, true);
    expect(taskNotifier.getTaskById(task.id)?.completedAt, isNotNull);
    expect(taskNotifier.getTaskById(task.id)?.completionCounted, true);

    final uncheckCounted = await taskNotifier.toggleComplete(task.id);
    expect(uncheckCounted, false);
    expect(taskNotifier.getTaskById(task.id)?.isCompleted, false);
    expect(taskNotifier.getTaskById(task.id)?.completedAt, isNull);
    expect(taskNotifier.getTaskById(task.id)?.completionCounted, true);

    final recheckCounted = await taskNotifier.toggleComplete(task.id);
    expect(recheckCounted, false);
    expect(taskNotifier.getTaskById(task.id)?.isCompleted, true);
  });

  test('TaskNotifier.addPomodoroToTask marks task complete and counted at goal',
      () async {
    await Hive.box('tasks').clear();
    final taskNotifier = TaskNotifier();
    final task =
        await taskNotifier.addTask(name: 'Goal task', estimatedPomodoros: 2);

    expect(await taskNotifier.addPomodoroToTask(task.id), false);
    expect(taskNotifier.getTaskById(task.id)?.isCompleted, false);

    expect(await taskNotifier.addPomodoroToTask(task.id), true);
    expect(taskNotifier.getTaskById(task.id)?.isCompleted, true);
    expect(taskNotifier.getTaskById(task.id)?.completionCounted, true);
    expect(taskNotifier.getTaskById(task.id)?.completedAt, isNotNull);
  });

  test('ProfileNotifier.resetProfile respects preserveGuest flag', () async {
    await StorageService.saveProfile(
      UserProfile(onboardingCompleted: true, isGuest: true, name: 'Ali'),
    );
    final guestNotifier = ProfileNotifier();
    await guestNotifier.resetProfile(preserveGuest: true);
    expect(guestNotifier.state.isGuest, true);
    expect(guestNotifier.state.name, 'Ali');

    await guestNotifier.resetProfile(preserveGuest: false);
    expect(guestNotifier.state.isGuest, false);
  });

  test('LeaderboardService weekKey and friend code generation work consistently',
      () async {
    await Hive.box('settings').delete('my_friend_code');
    final mon = LeaderboardService.currentWeekKey(DateTime(2026, 11, 23));
    final sun = LeaderboardService.currentWeekKey(DateTime(2026, 11, 29));
    expect(mon, '2026-11-23');
    expect(sun, '2026-11-23');

    final code = LeaderboardService.getOrCreateFriendCode();
    expect(code.startsWith('POM-'), true);
    expect(code.length, 10);
    expect(LeaderboardService.getOrCreateFriendCode(), code);
  });

  test('TimerNotifier records completion without UI and skipToNext avoids double increment',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await StorageService.clearAllData();
    await StorageService.saveSettings(AppSettings(focusMinutes: 25));
    await StorageService.saveProfile(
      UserProfile(onboardingCompleted: true, isGuest: true, coins: 0),
    );
    await StorageService.saveTimerSession(
      endTime: DateTime.now().subtract(const Duration(seconds: 2)),
      totalDuration: 25 * 60,
      modeName: TimerMode.focus.name,
      locked: false,
    );

    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(timerProvider);
    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(StorageService.getTodayPomodoros(), 1);
    expect(container.read(profileProvider).coins, 25);
    expect(container.read(timerProvider).sessionPomodoros, 1);
    expect(
      container.read(timerProvider).pendingCompletion?.completedMode,
      TimerMode.focus,
    );

    container.read(timerProvider.notifier).skipToNext();
    expect(container.read(timerProvider).mode, TimerMode.shortBreak);
    expect(container.read(timerProvider).sessionPomodoros, 1);
    expect(container.read(timerProvider).pendingCompletion, isNull);
  });

  test('UserProfile.effectiveStreak returns 0 when streak is expired (>1 day)', () {
    final now = DateTime.now();
    final twoDaysAgo = DateTime(now.year, now.month, now.day - 2);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    final expired = UserProfile(currentStreak: 12, lastActiveDate: twoDaysAgo);
    expect(expired.effectiveStreak, 0);

    final active = UserProfile(currentStreak: 12, lastActiveDate: yesterday);
    expect(active.effectiveStreak, 12);
  });

  test('TimerNotifier.updateSettings does not reset a paused timer', () async {
    await StorageService.clearAllData();
    await StorageService.saveSettings(AppSettings(focusMinutes: 25));
    final notifier = TimerNotifier();
    notifier.start();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    notifier.pause();

    // Simulate partial progress remaining by adjusting state check via updateSettings
    final beforeRemaining = notifier.state.timeRemaining;
    notifier.updateSettings(AppSettings(focusMinutes: 25, soundEnabled: false));
    expect(notifier.state.timeRemaining, beforeRemaining);

    // Explicitly verify non-full paused timer is preserved
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await StorageService.saveTimerSession(
      endTime: DateTime.now().add(const Duration(minutes: 10)),
      totalDuration: 25 * 60,
      modeName: TimerMode.focus.name,
    );
    final pausedNotifier = container.read(timerProvider.notifier);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    pausedNotifier.pause();
    final remainingAfterPause = container.read(timerProvider).timeRemaining;
    expect(remainingAfterPause, lessThan(25 * 60));

    pausedNotifier.updateSettings(AppSettings(focusMinutes: 30));
    expect(container.read(timerProvider).timeRemaining, remainingAfterPause);
    notifier.dispose();
  });
}
