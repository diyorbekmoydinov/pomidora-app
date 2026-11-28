import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage_service.dart';
import '../core/constants.dart';
import '../core/l10n.dart';
import '../models/app_settings.dart';
import '../services/notification_service.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SETTINGS NOTIFIER
// ═══════════════════════════════════════════════════════════════════════════════

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(StorageService.loadSettings());

  Future<void> update(AppSettings Function(AppSettings) updater) async {
    state = updater(state);
    await StorageService.saveSettings(state);
  }

  Future<void> setFocusMinutes(int minutes) async {
    await update((s) => s.copyWith(focusMinutes: minutes));
  }

  Future<void> setShortBreakMinutes(int minutes) async {
    await update((s) => s.copyWith(shortBreakMinutes: minutes));
  }

  Future<void> setLongBreakMinutes(int minutes) async {
    await update((s) => s.copyWith(longBreakMinutes: minutes));
  }

  Future<void> setSessionsBeforeLongBreak(int count) async {
    await update((s) => s.copyWith(sessionsBeforeLongBreak: count));
  }

  Future<void> setDailyGoal(int goal) async {
    await update((s) => s.copyWith(dailyGoal: goal));
    await NotificationService.rescheduleReminders();
  }

  Future<void> setAutoStartBreak(bool value) async {
    await update((s) => s.copyWith(autoStartBreak: value));
  }

  Future<void> setAutoStartFocus(bool value) async {
    await update((s) => s.copyWith(autoStartFocus: value));
  }

  Future<void> setVibration(bool value) async {
    await update((s) => s.copyWith(vibrationEnabled: value));
    await NotificationService.rescheduleReminders();
  }

  Future<void> setNotifications(bool value) async {
    await update((s) => s.copyWith(notificationsEnabled: value));
    await NotificationService.rescheduleReminders();
  }

  Future<void> setReminderEnabled(bool value) async {
    await update((s) => s.copyWith(reminderEnabled: value));
    await NotificationService.rescheduleReminders();
  }

  Future<void> setReminderInterval(int minutes) async {
    await update((s) => s.copyWith(reminderIntervalMinutes: minutes));
    await NotificationService.rescheduleReminders();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await update((s) => s.copyWith(themeMode: mode));
  }

  Future<void> setLanguage(AppLanguage lang) async {
    await update((s) => s.copyWith(language: lang));
    await NotificationService.rescheduleReminders();
  }

  Future<void> setSoundEnabled(bool value) async {
    await update((s) => s.copyWith(soundEnabled: value));
    await NotificationService.rescheduleReminders();
  }

  Future<void> setSelectedSound(TimerSound sound) async {
    await update((s) => s.copyWith(selectedSound: sound));
  }

  Future<void> setAmbientSound(AmbientSound sound) async {
    await update((s) => s.copyWith(ambientSound: sound));
  }

  Future<void> setAmbientVolume(double volume) async {
    await update((s) => s.copyWith(ambientVolume: volume.clamp(0.0, 1.0)));
  }

  Future<void> setStrictModeEnabled(bool value) async {
    await update((s) => s.copyWith(strictModeEnabled: value));
  }

  Future<void> setIronLockEnabled(bool value) async {
    await update((s) => s.copyWith(ironLockEnabled: value));
  }

  Future<void> setAccentColor(AppThemeAccent accent) async {
    await update((s) => s.copyWith(accentColor: accent));
  }

  Future<void> setAmoledDark(bool value) async {
    await update((s) => s.copyWith(amoledDark: value));
  }

  Future<void> setAutoDndEnabled(bool value) async {
    await update((s) => s.copyWith(autoDndEnabled: value));
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════════

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(),
);

/// Tema provider — settings dan themeMode ni oladi
final themeModeProvider = Provider<ThemeMode>(
  (ref) => ref.watch(settingsProvider).themeMode,
);

/// Aksent rang provider
final accentColorProvider = Provider<AppThemeAccent>(
  (ref) => ref.watch(settingsProvider).accentColor,
);

/// AMOLED qora fon provider
final amoledDarkProvider = Provider<bool>(
  (ref) => ref.watch(settingsProvider).amoledDark,
);

/// Til provider — settings dan language ni oladi
final appLanguageProvider = Provider<AppLanguage>(
  (ref) => ref.watch(settingsProvider).language,
);
