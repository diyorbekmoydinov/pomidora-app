import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pomodoro_flutter/app.dart';
import 'package:pomodoro_flutter/core/constants.dart';
import 'package:pomodoro_flutter/core/storage_service.dart';
import 'package:pomodoro_flutter/models/user_profile.dart';
import 'package:pomodoro_flutter/screens/achievements_screen.dart';
import 'package:pomodoro_flutter/screens/leaderboard_screen.dart';
import 'package:pomodoro_flutter/screens/music_screen.dart';
import 'package:pomodoro_flutter/screens/settings_screen.dart';
import 'package:pomodoro_flutter/screens/stats_screen.dart';
import 'package:pomodoro_flutter/screens/streak_screen.dart';
import 'package:pomodoro_flutter/screens/tasks_screen.dart';
import 'package:pomodoro_flutter/screens/timer_screen.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tempDir = await Directory.systemTemp.createTemp('pomidora_widget_test_');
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
    await Hive.box('profile').put('user_profile', {
      'onboardingCompleted': true,
      'isGuest': true,
    });
    await Hive.box('habits').put('h1', {
      'id': 'h1',
      'name': 'Ertalab mashq',
      'emoji': '🏋️',
      'targetDays': 7,
      'completedDates': <String>[],
    });
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('HomeScreen loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: PomodoroApp()),
    );
    await tester.pump();

    expect(find.byType(PomodoroApp), findsOneWidget);
  });

  testWidgets('MusicScreen, StreakScreen, and AchievementsScreen render cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: MusicScreen()),
      ),
    );
    await tester.pump();
    expect(find.byType(MusicScreen), findsOneWidget);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: StreakScreen()),
      ),
    );
    await tester.pump();
    expect(find.byType(StreakScreen), findsOneWidget);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AchievementsScreen()),
      ),
    );
    await tester.pump();
    expect(find.byType(AchievementsScreen), findsOneWidget);
  });

  testWidgets('StatsScreen charts and hourly/weekday storage work',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await StorageService.recordPomodoro(focusMinutes: 25);
    });
    final hourly = StorageService.getHourlyDistribution(days: 7);
    final weekday = StorageService.getWeekdayDistribution(days: 7);
    expect(hourly[DateTime.now().hour], greaterThanOrEqualTo(1));
    expect(weekday[DateTime.now().weekday], greaterThanOrEqualTo(1));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: StatsScreen())),
      ),
    );
    await tester.pump();
    expect(find.byType(StatsScreen), findsOneWidget);
    expect(AppThemeAccent.values.length, 6);

    // 30 kunlik bar chart rejimiga o'tishni sinash
    final thirtyDayBtn = find.text('30 kun');
    await tester.ensureVisible(thirtyDayBtn);
    await tester.pump();
    await tester.tap(thirtyDayBtn);
    await tester.pump();
    expect(find.byType(StatsScreen), findsOneWidget);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: SettingsScreen())),
      ),
    );
    await tester.pump();
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: TasksScreen())),
      ),
    );
    await tester.pump();
    expect(find.byType(TasksScreen), findsOneWidget);
    expect(TaskCategory.values.length, 8);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: LeaderboardScreen()),
      ),
    );
    await tester.pump();
    expect(find.byType(LeaderboardScreen), findsOneWidget);
  });

  testWidgets('EmergencyUnlockDialog unlocks via short phrase and 10s countdown',
      (WidgetTester tester) async {
    await tester.runAsync(() async {
      await StorageService.saveProfile(
        UserProfile(onboardingCompleted: true, isGuest: true, coins: 0),
      );
    });

    int unlockedCount = 0;

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: TextButton(
                  onPressed: () {
                    showDialog(
                      context: ctx,
                      barrierDismissible: false,
                      builder: (_) => EmergencyUnlockDialog(
                        penaltyCoins: 30,
                        onConfirmUnlock: () async {
                          unlockedCount++;
                        },
                      ),
                    );
                  },
                  child: const Text('Open Dialog'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Open Dialog'));
    await tester.pump();

    expect(
      find.text(
          "Tangangiz yo'q — tanga yechilmaydi, faqat bu seans bekor qilinadi."),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'men taslimman');
    await tester.pump();

    await tester.tap(find.text('Jarima bilan qulfni ochish'));
    await tester.pump();
    expect(unlockedCount, 1);

    await tester.tap(find.text('Open Dialog'));
    await tester.pump();

    final urgentBtn = find.text('⏳ 10 soniya kutib chiqish');
    await tester.ensureVisible(urgentBtn);
    await tester.pump();
    await tester.tap(urgentBtn);
    await tester.pump();
    for (int i = 0; i < 11; i++) {
      await tester.pump(const Duration(seconds: 1));
    }

    final unlockNowBtn = find.text('🔓 Hozir qulfni ochish');
    await tester.ensureVisible(unlockNowBtn);
    await tester.pump();
    await tester.tap(unlockNowBtn);
    await tester.pump();
    expect(unlockedCount, 2);
  });
}
