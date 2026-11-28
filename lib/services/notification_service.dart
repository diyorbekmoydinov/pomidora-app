import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../core/storage_service.dart';
import '../core/l10n.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifs =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static const int _reminderBaseId = 100;
  static const int _maxScheduledReminders = 8;
  static int _reminderEpoch = 0;

  static Future<void> init() async {
    tz.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = tzInfo.identifier;
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      debugPrint('⚠️ Timezone aniqlashda xato, fallback qo\'llanildi: $e');
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Tashkent'));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }
    }

    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _notifs.initialize(initSettings);
    _initialized = true;
  }

  static Future<void> requestPermissions() async {
    try {
      await _notifs
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      await _notifs
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    } catch (e) {
      debugPrint('⚠️ NotificationService.requestPermissions error: $e');
    }
  }

  static Future<void> scheduleTimerEndNotification({
    required int durationSeconds,
    required bool isFocus,
  }) async {
    if (!_initialized) return;
    final settings = StorageService.loadSettings();
    if (!settings.notificationsEnabled) return;

    final l10n = AppLocalizations(settings.language);
    final endTime = DateTime.now().add(Duration(seconds: durationSeconds));

    final title = isFocus ? l10n.notifTimerDone : l10n.notifBreakDone;
    final body = isFocus ? l10n.notifTimerDoneBody : l10n.notifBreakDoneBody;

    // Android 8+ da ovoz/vibratsiya sozlamasi ishlashi uchun kanal ID si parametrga mos bo'ladi
    final channelId =
        'timer_end_${settings.soundEnabled ? "s1" : "s0"}_${settings.vibrationEnabled ? "v1" : "v0"}';

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        l10n.navTimer,
        channelDescription: l10n.settingsNotifSection,
        importance: Importance.max,
        priority: Priority.max,
        playSound: settings.soundEnabled,
        enableVibration: settings.vibrationEnabled,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: settings.soundEnabled,
        presentBadge: true,
      ),
    );

    try {
      await _notifs.zonedSchedule(
        1,
        title,
        body,
        tz.TZDateTime.from(endTime, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('⚠️ exactAllowWhileIdle failed, falling back to inexact: $e');
      try {
        await _notifs.zonedSchedule(
          1,
          title,
          body,
          tz.TZDateTime.from(endTime, tz.local),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (err) {
        debugPrint('⚠️ Notification fallback failed: $err');
      }
    }
  }

  static Future<void> showTimerProgressNotification({
    required int durationSeconds,
    required bool isFocus,
  }) async {
    if (!_initialized) return;
    final settings = StorageService.loadSettings();
    if (!settings.notificationsEnabled) return;

    final l10n = AppLocalizations(settings.language);
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    final timeStr =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    final title = isFocus
        ? l10n.notifLiveFocusTitle(timeStr)
        : l10n.notifLiveBreakTitle(timeStr);
    final body = isFocus ? l10n.notifLiveFocusBody : l10n.notifLiveBreakBody;

    try {
      await _notifs.show(
        2,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'pomodoro_live_timer_v2',
            l10n.navTimer,
            channelDescription: l10n.notifLiveFocusBody,
            importance: Importance.low,
            priority: Priority.low,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            playSound: false,
            enableVibration: false,
            showWhen: false,
            color: const Color(0xFFFF5252),
            icon: '@mipmap/launcher_icon',
            subText: isFocus ? l10n.timerModeFocus : l10n.timerModeShortBreak,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: false,
            presentSound: false,
            presentBadge: false,
          ),
        ),
      );
    } catch (e) {
      debugPrint('⚠️ showTimerProgressNotification error: $e');
    }
  }

  static Future<void> cancelTimerProgressNotification() async {
    if (!_initialized) return;
    try {
      await _notifs.cancel(2);
    } catch (_) {}
  }

  static Future<void> cancelTimerNotification() async {
    if (!_initialized) return;
    try {
      await _notifs.cancel(1);
    } catch (_) {}
  }

  static Future<void> cancelScheduledReminders() async {
    _reminderEpoch++;
    if (!_initialized) return;
    try {
      await _notifs.cancel(99);
    } catch (_) {}
    for (int i = 0; i < _maxScheduledReminders; i++) {
      try {
        await _notifs.cancel(_reminderBaseId + i);
      } catch (_) {}
    }
  }

  /// Ilova yopiq bo'lganda ham ishlashi uchun kelgusi 48 soatlik eslatmalarni rejalashtirish
  static Future<void> rescheduleReminders() async {
    if (!_initialized) return;
    await cancelScheduledReminders();
    final myEpoch = _reminderEpoch;

    final settings = StorageService.loadSettings();
    if (!settings.reminderEnabled || !settings.notificationsEnabled) return;

    final l10n = AppLocalizations(settings.language);
    final intervalMinutes = settings.reminderIntervalMinutes.clamp(15, 720);
    final todayRemaining =
        settings.dailyGoal - StorageService.getTodayPomodoros();
    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final horizon = now.add(const Duration(hours: 48));

    final channelId =
        'reminder_channel_${settings.soundEnabled ? "s1" : "s0"}_${settings.vibrationEnabled ? "v1" : "v0"}';
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        l10n.settingsReminderEnabled,
        channelDescription: l10n.settingsReminderEnabled,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        enableVibration: settings.vibrationEnabled,
        playSound: settings.soundEnabled,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: settings.soundEnabled,
      ),
    );

    DateTime candidate = now.add(Duration(minutes: intervalMinutes));
    int scheduled = 0;

    while (scheduled < _maxScheduledReminders && !candidate.isAfter(horizon)) {
      if (myEpoch != _reminderEpoch) return;
      if (candidate.hour >= 23) {
        candidate =
            DateTime(candidate.year, candidate.month, candidate.day + 1, 8, 0);
        continue;
      }
      if (candidate.hour < 8) {
        candidate =
            DateTime(candidate.year, candidate.month, candidate.day, 8, 0);
        continue;
      }
      if (!candidate.isAfter(todayEnd) && todayRemaining <= 0) {
        candidate =
            DateTime(todayEnd.year, todayEnd.month, todayEnd.day + 1, 8, 0);
        continue;
      }

      final remainingForSlot =
          !candidate.isAfter(todayEnd) ? todayRemaining : settings.dailyGoal;

      try {
        await _notifs.zonedSchedule(
          _reminderBaseId + scheduled,
          l10n.notifReminderTitle,
          l10n.notifRemainingBody(remainingForSlot),
          tz.TZDateTime.from(candidate, tz.local),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        debugPrint('⚠️ Reminder schedule error: $e');
        break;
      }
      if (myEpoch != _reminderEpoch) return;

      scheduled++;
      candidate = candidate.add(Duration(minutes: intervalMinutes));
    }
  }

  static Future<void> showStrictModeBrokenNotification() async {
    if (!_initialized) return;
    final settings = StorageService.loadSettings();
    if (!settings.notificationsEnabled) return;

    final l10n = AppLocalizations(settings.language);
    final channelId =
        'pomodoro_strict_${settings.soundEnabled ? "s1" : "s0"}_${settings.vibrationEnabled ? "v1" : "v0"}';

    try {
      await _notifs.show(
        999,
        l10n.strictModeBrokenTitle,
        l10n.strictModeBrokenBody,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            l10n.settingsStrictMode,
            importance: Importance.max,
            priority: Priority.high,
            enableVibration: settings.vibrationEnabled,
            playSound: settings.soundEnabled,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentSound: settings.soundEnabled,
          ),
        ),
      );
    } catch (_) {}
  }

  static Future<void> showReminderNotification(int remaining) async {
    if (!_initialized) return;
    final settings = StorageService.loadSettings();
    if (!settings.notificationsEnabled) return;

    final l10n = AppLocalizations(settings.language);
    final title = remaining > 0
        ? l10n.notifReminderTitle
        : l10n.notifGoalReachedTitle;
    final body = remaining > 0
        ? l10n.notifRemainingBody(remaining)
        : l10n.notifGoalReachedBody(settings.dailyGoal);

    try {
      await _notifs.show(
        99,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'reminder_channel',
            l10n.settingsReminderEnabled,
            channelDescription: l10n.settingsReminderEnabled,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            enableVibration: settings.vibrationEnabled,
            playSound: settings.soundEnabled,
          ),
          iOS: DarwinNotificationDetails(
            presentSound: settings.soundEnabled,
          ),
        ),
      );
    } catch (_) {}
  }

  static Future<void> showLockEscapeWarning() async {
    if (!_initialized) return;
    final settings = StorageService.loadSettings();
    final l10n = AppLocalizations(settings.language);
    try {
      await _notifs.show(
        998,
        l10n.ironLockEscapeAlertTitle,
        l10n.ironLockEscapeAlertBody,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'iron_lock_alert',
            l10n.ironLockShort,
            channelDescription: l10n.ironLockDesc,
            importance: Importance.max,
            priority: Priority.max,
            enableVibration: true,
            playSound: true,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
          ),
        ),
      );
    } catch (_) {}
  }
}
