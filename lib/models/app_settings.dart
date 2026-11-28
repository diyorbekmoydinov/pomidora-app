import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/l10n.dart';

class AppSettings {
  int focusMinutes;
  int shortBreakMinutes;
  int longBreakMinutes;
  int sessionsBeforeLongBreak;
  int dailyGoal;
  bool autoStartBreak;
  bool autoStartFocus;
  bool vibrationEnabled;
  bool notificationsEnabled;
  bool reminderEnabled;
  int reminderIntervalMinutes; // 30, 60, 120, 180
  bool soundEnabled;
  TimerSound selectedSound;
  ThemeMode themeMode;
  AppLanguage language;
  AmbientSound ambientSound;
  double ambientVolume;
  bool strictModeEnabled;
  bool ironLockEnabled;
  AppThemeAccent accentColor;
  bool amoledDark;
  bool autoDndEnabled;

  AppSettings({
    this.focusMinutes = DefaultDurations.focusMinutes,
    this.shortBreakMinutes = DefaultDurations.shortBreakMinutes,
    this.longBreakMinutes = DefaultDurations.longBreakMinutes,
    this.sessionsBeforeLongBreak = DefaultDurations.sessionsBeforeLongBreak,
    this.dailyGoal = DefaultDurations.dailyGoal,
    this.autoStartBreak = false,
    this.autoStartFocus = false,
    this.vibrationEnabled = true,
    this.notificationsEnabled = true,
    this.reminderEnabled = true,
    this.reminderIntervalMinutes = 60,
    this.soundEnabled = true,
    this.selectedSound = TimerSound.bell,
    this.themeMode = ThemeMode.light,
    this.language = AppLanguage.uz,
    this.ambientSound = AmbientSound.none,
    this.ambientVolume = 0.45,
    this.strictModeEnabled = false,
    this.ironLockEnabled = false,
    this.accentColor = AppThemeAccent.red,
    this.amoledDark = true,
    this.autoDndEnabled = false,
  });

  int getDuration(TimerMode mode) {
    switch (mode) {
      case TimerMode.focus:
        return focusMinutes * 60;
      case TimerMode.shortBreak:
        return shortBreakMinutes * 60;
      case TimerMode.longBreak:
        return longBreakMinutes * 60;
    }
  }

  // ── JSON Serialization ──

  Map<String, dynamic> toMap() => {
        'focusMinutes': focusMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'longBreakMinutes': longBreakMinutes,
        'sessionsBeforeLongBreak': sessionsBeforeLongBreak,
        'dailyGoal': dailyGoal,
        'autoStartBreak': autoStartBreak,
        'autoStartFocus': autoStartFocus,
        'vibrationEnabled': vibrationEnabled,
        'notificationsEnabled': notificationsEnabled,
        'reminderEnabled': reminderEnabled,
        'reminderIntervalMinutes': reminderIntervalMinutes,
        'soundEnabled': soundEnabled,
        'selectedSound': selectedSound.storageIndex,
        'themeMode': themeMode.index,
        'language': language.storageIndex,
        'ambientSound': ambientSound.index,
        'ambientVolume': ambientVolume,
        'strictModeEnabled': strictModeEnabled,
        'ironLockEnabled': ironLockEnabled,
        'accentColor': accentColor.index,
        'amoledDark': amoledDark,
        'autoDndEnabled': autoDndEnabled,
      };

  factory AppSettings.fromMap(Map<dynamic, dynamic> map) => AppSettings(
        focusMinutes:
            ((map['focusMinutes'] as num?)?.toInt() ?? DefaultDurations.focusMinutes)
                .clamp(5, 180),
        shortBreakMinutes: ((map['shortBreakMinutes'] as num?)?.toInt() ??
                DefaultDurations.shortBreakMinutes)
            .clamp(1, 15),
        longBreakMinutes: ((map['longBreakMinutes'] as num?)?.toInt() ??
                DefaultDurations.longBreakMinutes)
            .clamp(5, 30),
        sessionsBeforeLongBreak:
            ((map['sessionsBeforeLongBreak'] as num?)?.toInt() ??
                    DefaultDurations.sessionsBeforeLongBreak)
                .clamp(2, 8),
        dailyGoal:
            ((map['dailyGoal'] as num?)?.toInt() ?? DefaultDurations.dailyGoal)
                .clamp(1, 20),
        autoStartBreak: map['autoStartBreak'] as bool? ?? false,
        autoStartFocus: map['autoStartFocus'] as bool? ?? false,
        vibrationEnabled: map['vibrationEnabled'] as bool? ?? true,
        notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
        reminderEnabled: map['reminderEnabled'] as bool? ?? true,
        reminderIntervalMinutes:
            ((map['reminderIntervalMinutes'] as num?)?.toInt() ?? 60)
                .clamp(15, 720),
        soundEnabled: map['soundEnabled'] as bool? ?? true,
        selectedSound: TimerSoundExt.fromIndex(
            (map['selectedSound'] as num?)?.toInt() ?? 0),
        themeMode: ThemeMode.values[((map['themeMode'] as num?)?.toInt() ?? 1)
            .clamp(0, ThemeMode.values.length - 1)],
        language: AppLanguageExt.fromIndex(
            (map['language'] as num?)?.toInt() ?? 0),
        ambientSound: AmbientSound.values[
            ((map['ambientSound'] as num?)?.toInt() ?? 0)
                .clamp(0, AmbientSound.values.length - 1)],
        ambientVolume:
            ((map['ambientVolume'] as num?)?.toDouble() ?? 0.45).clamp(0.0, 1.0),
        strictModeEnabled: map['strictModeEnabled'] as bool? ?? false,
        ironLockEnabled: map['ironLockEnabled'] as bool? ?? false,
        accentColor: AppThemeAccent.values[
            ((map['accentColor'] as num?)?.toInt() ?? 0)
                .clamp(0, AppThemeAccent.values.length - 1)],
        amoledDark: map['amoledDark'] as bool? ?? true,
        autoDndEnabled: map['autoDndEnabled'] as bool? ?? false,
      );

  AppSettings copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? sessionsBeforeLongBreak,
    int? dailyGoal,
    bool? autoStartBreak,
    bool? autoStartFocus,
    bool? vibrationEnabled,
    bool? notificationsEnabled,
    bool? reminderEnabled,
    int? reminderIntervalMinutes,
    bool? soundEnabled,
    TimerSound? selectedSound,
    ThemeMode? themeMode,
    AppLanguage? language,
    AmbientSound? ambientSound,
    double? ambientVolume,
    bool? strictModeEnabled,
    bool? ironLockEnabled,
    AppThemeAccent? accentColor,
    bool? amoledDark,
    bool? autoDndEnabled,
  }) =>
      AppSettings(
        focusMinutes: focusMinutes ?? this.focusMinutes,
        shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
        longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
        sessionsBeforeLongBreak:
            sessionsBeforeLongBreak ?? this.sessionsBeforeLongBreak,
        dailyGoal: dailyGoal ?? this.dailyGoal,
        autoStartBreak: autoStartBreak ?? this.autoStartBreak,
        autoStartFocus: autoStartFocus ?? this.autoStartFocus,
        vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderIntervalMinutes:
            reminderIntervalMinutes ?? this.reminderIntervalMinutes,
        soundEnabled: soundEnabled ?? this.soundEnabled,
        selectedSound: selectedSound ?? this.selectedSound,
        themeMode: themeMode ?? this.themeMode,
        language: language ?? this.language,
        ambientSound: ambientSound ?? this.ambientSound,
        ambientVolume: ambientVolume ?? this.ambientVolume,
        strictModeEnabled: strictModeEnabled ?? this.strictModeEnabled,
        ironLockEnabled: ironLockEnabled ?? this.ironLockEnabled,
        accentColor: accentColor ?? this.accentColor,
        amoledDark: amoledDark ?? this.amoledDark,
        autoDndEnabled: autoDndEnabled ?? this.autoDndEnabled,
      );
}
