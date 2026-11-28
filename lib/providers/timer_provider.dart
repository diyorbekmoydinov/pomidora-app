import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../core/constants.dart';
import '../core/storage_service.dart';
import '../models/app_settings.dart';
import '../core/sound_service.dart';
import 'settings_provider.dart';
import 'profile_provider.dart';
import 'task_provider.dart';
import 'habits_provider.dart';
import 'today_stats_provider.dart';
import '../services/notification_service.dart';
import '../services/lock_mode_service.dart';
import '../services/home_widget_service.dart';
import '../services/dnd_service.dart';
import '../services/leaderboard_service.dart';
import '../services/cloud_sync_service.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// TIMER STATE
// ═══════════════════════════════════════════════════════════════════════════════

@immutable
class TimerCompletionEvent {
  final int id;
  final TimerMode completedMode;
  final bool completedLocked;
  final List<Achievement> newAchievements;

  const TimerCompletionEvent({
    required this.id,
    required this.completedMode,
    required this.completedLocked,
    this.newAchievements = const [],
  });
}

@immutable
class TimerState {
  final TimerMode mode;
  final int timeRemaining;
  final int totalDuration;
  final bool isRunning;
  final bool isLocked;
  final bool lastCompletedWasLocked;
  final int completedPomodoros;
  final int sessionPomodoros; // 4-talik seans ichidagi pomodoro soni
  final String? activeTaskId;
  final TimerCompletionEvent? pendingCompletion;

  const TimerState({
    this.mode = TimerMode.focus,
    this.timeRemaining = 25 * 60,
    this.totalDuration = 25 * 60,
    this.isRunning = false,
    this.isLocked = false,
    this.lastCompletedWasLocked = false,
    this.completedPomodoros = 0,
    this.sessionPomodoros = 0,
    this.activeTaskId,
    this.pendingCompletion,
  });

  double get progress {
    if (totalDuration == 0) return 0;
    return 1 - (timeRemaining / totalDuration);
  }

  String get formattedTime {
    final m = timeRemaining ~/ 60;
    final s = timeRemaining % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  TimerState copyWith({
    TimerMode? mode,
    int? timeRemaining,
    int? totalDuration,
    bool? isRunning,
    bool? isLocked,
    bool? lastCompletedWasLocked,
    int? completedPomodoros,
    int? sessionPomodoros,
    String? activeTaskId,
    bool clearActiveTask = false,
    TimerCompletionEvent? pendingCompletion,
    bool clearPendingCompletion = false,
  }) =>
      TimerState(
        mode: mode ?? this.mode,
        timeRemaining: timeRemaining ?? this.timeRemaining,
        totalDuration: totalDuration ?? this.totalDuration,
        isRunning: isRunning ?? this.isRunning,
        isLocked: isLocked ?? this.isLocked,
        lastCompletedWasLocked:
            lastCompletedWasLocked ?? this.lastCompletedWasLocked,
        completedPomodoros: completedPomodoros ?? this.completedPomodoros,
        sessionPomodoros: sessionPomodoros ?? this.sessionPomodoros,
        activeTaskId:
            clearActiveTask ? null : (activeTaskId ?? this.activeTaskId),
        pendingCompletion: clearPendingCompletion
            ? null
            : (pendingCompletion ?? this.pendingCompletion),
      );
}

// ═══════════════════════════════════════════════════════════════════════════════
// TIMER NOTIFIER
// ═══════════════════════════════════════════════════════════════════════════════

class TimerNotifier extends StateNotifier<TimerState> {
  static const int ironLockBonusCoins = 15;

  final Ref? _ref;
  Timer? _timer;
  DateTime? _endTime;
  late AppSettings _settings;
  VoidCallback? onTimerComplete;
  bool _isCompleting = false;
  int _completionSeq = 0;

  TimerNotifier({Ref? ref})
      : _ref = ref,
        super(const TimerState()) {
    _settings = StorageService.loadSettings();
    final duration = _settings.getDuration(TimerMode.focus);
    state = TimerState(
      timeRemaining: duration,
      totalDuration: duration,
    );
    _restoreActiveSession();
  }

  void consumePendingCompletion() {
    if (state.pendingCompletion != null) {
      state = state.copyWith(clearPendingCompletion: true);
    }
  }

  void _setWakelock(bool enable) {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;
    try {
      WakelockPlus.toggle(enable: enable).catchError((_) {});
    } catch (_) {}
  }

  int _remainingSeconds(DateTime endTime) {
    final ms = endTime.difference(DateTime.now()).inMilliseconds;
    if (ms <= 0) return 0;
    return (ms / 1000).ceil();
  }

  void _restoreActiveSession() {
    try {
      final session = StorageService.loadTimerSession();
      if (session != null) {
        final endTimeMillis = (session['endTime'] as num?)?.toInt();
        if (endTimeMillis != null) {
          final savedEndTime =
              DateTime.fromMillisecondsSinceEpoch(endTimeMillis);
          final remaining = _remainingSeconds(savedEndTime);
          final modeName = session['mode'] as String? ?? TimerMode.focus.name;
          final mode = TimerMode.values.firstWhere(
            (m) => m.name == modeName,
            orElse: () => TimerMode.focus,
          );
          final totalDuration =
              (session['totalDuration'] as num?)?.toInt() ??
                  _settings.getDuration(mode);
          final activeTaskId = session['activeTaskId'] as String?;
          final wasLocked =
              (session['locked'] as bool? ?? false) && mode == TimerMode.focus;
          final isFocus = mode == TimerMode.focus;

          if (remaining > 0) {
            _endTime = savedEndTime;
            state = state.copyWith(
              mode: mode,
              timeRemaining: remaining,
              totalDuration: totalDuration,
              isRunning: true,
              isLocked: wasLocked,
              lastCompletedWasLocked: false,
              activeTaskId: activeTaskId,
            );
            _setWakelock(true);
            if (wasLocked) {
              LockModeService.enable();
            }
            NotificationService.showTimerProgressNotification(
              durationSeconds: remaining,
              isFocus: isFocus,
            );
            HomeWidgetService.syncFromStorage(
              isRunning: isFocus,
              endTimeMillis: savedEndTime.millisecondsSinceEpoch,
            );
            if (isFocus) {
              if (_settings.autoDndEnabled) {
                DndService.enableIfPermitted();
              }
              SoundService.playAmbient(
                _settings.ambientSound,
                volume: _settings.ambientVolume,
              );
            }
            _startTicker();
          } else {
            StorageService.clearTimerSession();
            _endTime = null;
            state = state.copyWith(
              mode: mode,
              timeRemaining: 0,
              totalDuration: totalDuration,
              isRunning: false,
              isLocked: wasLocked,
              activeTaskId: activeTaskId,
            );
            Future.microtask(() => _onComplete());
          }
        }
      }
    } catch (e) {
      debugPrint('⚠️ TimerNotifier._restoreActiveSession error: $e');
    }
  }

  void updateSettings(AppSettings settings) {
    _settings = settings;
    if (!state.isRunning && state.timeRemaining == state.totalDuration) {
      final duration = _settings.getDuration(state.mode);
      state = state.copyWith(
        timeRemaining: duration,
        totalDuration: duration,
      );
    }
  }

  void start({bool locked = false}) {
    if (state.isRunning) return;
    if (state.timeRemaining <= 0) {
      final freshDuration = _settings.getDuration(state.mode);
      state = state.copyWith(
        timeRemaining: freshDuration,
        totalDuration: freshDuration,
      );
    }
    if (state.timeRemaining <= 0) return;
    final isFocus = state.mode == TimerMode.focus;
    final shouldLock = isFocus && (locked || _settings.ironLockEnabled);

    AppHaptics.light();
    state = state.copyWith(
      isRunning: true,
      isLocked: shouldLock,
      lastCompletedWasLocked: false,
      clearPendingCompletion: true,
    );
    _setWakelock(true);

    if (shouldLock) {
      LockModeService.enable();
    }

    NotificationService.scheduleTimerEndNotification(
      durationSeconds: state.timeRemaining,
      isFocus: isFocus,
    );

    NotificationService.showTimerProgressNotification(
      durationSeconds: state.timeRemaining,
      isFocus: isFocus,
    );

    _endTime = DateTime.now().add(Duration(seconds: state.timeRemaining));
    StorageService.saveTimerSession(
      endTime: _endTime!,
      totalDuration: state.totalDuration,
      modeName: state.mode.name,
      activeTaskId: state.activeTaskId,
      locked: shouldLock,
    );

    _startTicker();

    HomeWidgetService.syncFromStorage(
      isRunning: isFocus,
      endTimeMillis: _endTime!.millisecondsSinceEpoch,
    );

    if (isFocus) {
      if (_settings.autoDndEnabled) {
        DndService.enableIfPermitted();
      }
      SoundService.playAmbient(
        _settings.ambientSound,
        volume: _settings.ambientVolume,
      );
    }
  }

  void _startTicker() {
    final isFocus = state.mode == TimerMode.focus;
    int lastNotifUpdate = state.timeRemaining;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (_endTime != null) {
        final remaining = _remainingSeconds(_endTime!);
        if (remaining > 0) {
          if (state.timeRemaining != remaining) {
            state = state.copyWith(timeRemaining: remaining);
            if (lastNotifUpdate - remaining >= 5) {
              lastNotifUpdate = remaining;
              NotificationService.showTimerProgressNotification(
                durationSeconds: remaining,
                isFocus: isFocus,
              );
            }
          }
        } else {
          _timer?.cancel();
          _endTime = null;
          StorageService.clearTimerSession();
          state = state.copyWith(isRunning: false, timeRemaining: 0);
          _onComplete();
        }
      }
    });
  }

  void resyncTimer() {
    DateTime? targetEndTime = _endTime;
    bool sessionLocked = state.isLocked;
    TimerMode sessionMode = state.mode;
    int sessionTotalDuration = state.totalDuration;
    String? sessionActiveTaskId = state.activeTaskId;

    if (targetEndTime == null) {
      final session = StorageService.loadTimerSession();
      if (session != null) {
        final millis = (session['endTime'] as num?)?.toInt();
        if (millis != null) {
          targetEndTime = DateTime.fromMillisecondsSinceEpoch(millis);
          _endTime = targetEndTime;
          final modeName = session['mode'] as String? ?? TimerMode.focus.name;
          sessionMode = TimerMode.values.firstWhere(
            (m) => m.name == modeName,
            orElse: () => TimerMode.focus,
          );
          sessionTotalDuration =
              (session['totalDuration'] as num?)?.toInt() ??
                  _settings.getDuration(sessionMode);
          sessionActiveTaskId = session['activeTaskId'] as String?;
          sessionLocked = (session['locked'] as bool? ?? false) &&
              sessionMode == TimerMode.focus;
        }
      }
    }

    if (targetEndTime != null) {
      final remaining = _remainingSeconds(targetEndTime);
      if (remaining > 0) {
        state = state.copyWith(
          mode: sessionMode,
          timeRemaining: remaining,
          totalDuration: sessionTotalDuration,
          isRunning: true,
          isLocked: sessionLocked,
          activeTaskId: sessionActiveTaskId,
        );
        _setWakelock(true);
        _startTicker();
      } else {
        _timer?.cancel();
        _endTime = null;
        StorageService.clearTimerSession();
        state = state.copyWith(
          mode: sessionMode,
          totalDuration: sessionTotalDuration,
          isRunning: false,
          timeRemaining: 0,
          isLocked: sessionLocked,
          activeTaskId: sessionActiveTaskId,
        );
        NotificationService.cancelTimerProgressNotification();
        _onComplete();
      }
    }
  }

  void pause() {
    // Temir intizom faol bo'lganda oddiy pauza bloklanadi
    if (state.isLocked && state.isRunning) return;
    _timer?.cancel();
    _endTime = null;
    _setWakelock(false);
    StorageService.clearTimerSession();
    AppHaptics.light();
    state = state.copyWith(isRunning: false, isLocked: false);
    NotificationService.cancelTimerNotification();
    NotificationService.cancelTimerProgressNotification();
    SoundService.stopAmbient();
    DndService.disableIfWasEnabled();
    HomeWidgetService.syncFromStorage(isRunning: false);
  }

  void reset() {
    if (state.isLocked && state.isRunning) return;
    _timer?.cancel();
    _endTime = null;
    _setWakelock(false);
    StorageService.clearTimerSession();
    AppHaptics.medium();
    final duration = _settings.getDuration(state.mode);
    state = state.copyWith(
      isRunning: false,
      isLocked: false,
      timeRemaining: duration,
      totalDuration: duration,
      clearPendingCompletion: true,
    );
    NotificationService.cancelTimerNotification();
    NotificationService.cancelTimerProgressNotification();
    SoundService.stopAmbient();
    DndService.disableIfWasEnabled();
    HomeWidgetService.syncFromStorage(isRunning: false);
  }

  /// Faqat maxsus favqulodda taslim bo'lish oynasidan o'tgandagina chaqiriladi
  Future<void> emergencyUnlockAndStop() async {
    _timer?.cancel();
    _endTime = null;
    final duration = _settings.getDuration(state.mode);
    state = state.copyWith(
      isRunning: false,
      isLocked: false,
      lastCompletedWasLocked: false,
      timeRemaining: duration,
      totalDuration: duration,
      clearPendingCompletion: true,
    );
    await StorageService.clearTimerSession();
    _setWakelock(false);
    await LockModeService.disable();
    AppHaptics.heavy();
    await NotificationService.cancelTimerNotification();
    await NotificationService.cancelTimerProgressNotification();
    await SoundService.stopAmbient();
    await DndService.disableIfWasEnabled();
    await HomeWidgetService.syncFromStorage(isRunning: false);
  }

  void setMode(TimerMode mode) {
    if (state.isLocked && state.isRunning) return;
    _timer?.cancel();
    _endTime = null;
    _setWakelock(false);
    StorageService.clearTimerSession();
    NotificationService.cancelTimerNotification();
    NotificationService.cancelTimerProgressNotification();
    SoundService.stopAmbient();
    DndService.disableIfWasEnabled();
    HomeWidgetService.syncFromStorage(isRunning: false);
    final duration = _settings.getDuration(mode);
    state = state.copyWith(
      mode: mode,
      isRunning: false,
      isLocked: false,
      timeRemaining: duration,
      totalDuration: duration,
      clearPendingCompletion: true,
    );
  }

  void setActiveTask(String? taskId) {
    if (state.isLocked && state.isRunning && taskId == null) return;
    if (taskId == null) {
      state = state.copyWith(clearActiveTask: true);
    } else {
      state = state.copyWith(activeTaskId: taskId);
    }
    if (state.isRunning && _endTime != null) {
      StorageService.saveTimerSession(
        endTime: _endTime!,
        totalDuration: state.totalDuration,
        modeName: state.mode.name,
        activeTaskId: state.activeTaskId,
        locked: state.isLocked,
      );
    }
  }

  void skipToNext() {
    if (state.isLocked && state.isRunning) return;
    AppHaptics.medium();
    _timer?.cancel();
    _endTime = null;
    _setWakelock(false);
    StorageService.clearTimerSession();
    NotificationService.cancelTimerNotification();
    NotificationService.cancelTimerProgressNotification();
    DndService.disableIfWasEnabled();
    HomeWidgetService.syncFromStorage(isRunning: false);
    if (state.mode == TimerMode.focus) {
      // Agar focus taymeri tabiiy tugagan bo'lsa (timeRemaining == 0), sessionPomodoros allaqachon +1 qilingan
      final nextSession = state.timeRemaining == 0
          ? state.sessionPomodoros
          : state.sessionPomodoros + 1;
      final nextMode = nextSession % _settings.sessionsBeforeLongBreak == 0
          ? TimerMode.longBreak
          : TimerMode.shortBreak;
      final duration = _settings.getDuration(nextMode);
      state = state.copyWith(
        mode: nextMode,
        isRunning: false,
        isLocked: false,
        lastCompletedWasLocked: false,
        timeRemaining: duration,
        totalDuration: duration,
        sessionPomodoros: nextSession,
        clearPendingCompletion: true,
      );
      SoundService.stopAmbient();
      if (_settings.autoStartBreak) {
        start();
      }
    } else {
      final duration = _settings.getDuration(TimerMode.focus);
      state = state.copyWith(
        mode: TimerMode.focus,
        isRunning: false,
        isLocked: false,
        lastCompletedWasLocked: false,
        timeRemaining: duration,
        totalDuration: duration,
        clearPendingCompletion: true,
      );
      // Agar autoStartFocus yoqilgan bo'lsa va faol tugallanmagan vazifa bor bo'lsa boshlaymiz
      final activeTaskValid = state.activeTaskId != null &&
          (_ref
                  ?.read(taskProvider.notifier)
                  .getTaskById(state.activeTaskId!)
                  ?.isCompleted ==
              false);
      if (_settings.autoStartFocus &&
          (!_settings.ironLockEnabled || activeTaskValid)) {
        start(locked: _settings.ironLockEnabled);
      }
    }
  }

  Future<void> _onComplete() async {
    if (_isCompleting || !mounted) return;
    _isCompleting = true;
    try {
      final completedMode = state.mode;
      final wasLocked = state.isLocked;
      final activeTaskId = state.activeTaskId;
      final totalDuration = state.totalDuration;

      _setWakelock(false);
      if (completedMode == TimerMode.focus) {
        state = state.copyWith(
          isRunning: false,
          timeRemaining: 0,
          isLocked: false,
          lastCompletedWasLocked: wasLocked,
          completedPomodoros: state.completedPomodoros + 1,
          sessionPomodoros: state.sessionPomodoros + 1,
        );
      } else {
        state = state.copyWith(
          isRunning: false,
          timeRemaining: 0,
          isLocked: false,
          lastCompletedWasLocked: false,
        );
      }

      if (wasLocked) {
        await LockModeService.disable();
      }
      AppHaptics.heavy();
      await NotificationService.cancelTimerNotification();
      await NotificationService.cancelTimerProgressNotification();
      await SoundService.stopAmbient();
      await DndService.disableIfWasEnabled();
      if (!mounted) return;

      List<Achievement> newAchievements = [];
      if (completedMode == TimerMode.focus) {
        final focusMinutes = totalDuration > 0
            ? (totalDuration / 60).round().clamp(1, 360)
            : _settings.focusMinutes;
        String? categoryKey;
        bool taskNewlyCompleted = false;

        if (activeTaskId != null && _ref != null && mounted) {
          final taskNotifier = _ref.read(taskProvider.notifier);
          final task = taskNotifier.getTaskById(activeTaskId);
          if (task != null) {
            categoryKey = task.category.name;
            taskNewlyCompleted =
                await taskNotifier.addPomodoroToTask(activeTaskId);
          }
        }
        if (!mounted) return;

        await StorageService.recordPomodoro(
          focusMinutes: focusMinutes,
          categoryName: categoryKey,
        );

        if (_ref != null && mounted) {
          final profileNotifier = _ref.read(profileProvider.notifier);
          newAchievements = await profileNotifier.recordPomodoro(
            focusMinutes: focusMinutes,
            bonusCoins: wasLocked ? ironLockBonusCoins : 0,
          );
          if (taskNewlyCompleted && mounted) {
            final taskAchievements =
                await profileNotifier.recordTaskCompletion();
            newAchievements = [...newAchievements, ...taskAchievements];
          }
          if (mounted) {
            _ref.read(todayStatsProvider.notifier).refresh();
            _ref.read(dailyLogProvider.notifier).refreshIfToday();
            _ref.read(todayGoalProvider.notifier).refresh();
          }
        }

        await HomeWidgetService.syncFromStorage(isRunning: false);
        await NotificationService.rescheduleReminders();
        LeaderboardService.syncMyStats();
        CloudSyncService.backupToCloud();
      } else {
        await HomeWidgetService.syncFromStorage(isRunning: false);
      }

      await SoundService.playTimerComplete();

      if (!mounted) return;
      _completionSeq++;
      state = state.copyWith(
        pendingCompletion: TimerCompletionEvent(
          id: _completionSeq,
          completedMode: completedMode,
          completedLocked: wasLocked,
          newAchievements: newAchievements,
        ),
      );
      onTimerComplete?.call();
    } finally {
      _isCompleting = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _setWakelock(false);
    if (state.isLocked) {
      LockModeService.disable();
    }
    DndService.disableIfWasEnabled();
    super.dispose();
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PROVIDERS
// ═══════════════════════════════════════════════════════════════════════════════

final timerProvider = StateNotifierProvider<TimerNotifier, TimerState>(
  (ref) {
    final notifier = TimerNotifier(ref: ref);
    ref.listen(settingsProvider, (prev, next) {
      notifier.updateSettings(next);
    });
    return notifier;
  },
);
