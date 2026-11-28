import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../core/l10n.dart';
import '../core/storage_service.dart';

/// Android uy ekrani widgeti bilan sinxronizatsiya va tez boshlash xizmati.
class HomeWidgetService {
  static const MethodChannel _channel =
      MethodChannel('uz.pomodorotimer/home_widget');

  static void initActionListener(void Function(String action) onAction) {
    if (kIsWeb || !Platform.isAndroid) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onWidgetAction' && call.arguments is String) {
        onAction(call.arguments as String);
      }
    });
  }

  static Future<String?> consumePendingAction() async {
    if (kIsWeb || !Platform.isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>('getPendingAction');
    } catch (_) {
      return null;
    }
  }

  static Future<bool> requestPinWidget() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      final res = await _channel.invokeMethod<bool>('pinWidget');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> syncFromStorage({
    bool isRunning = false,
    int endTimeMillis = 0,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final settings = StorageService.loadSettings();
      final profile = StorageService.loadProfile();
      final l10n = AppLocalizations(settings.language);
      final todayPomodoros = StorageService.getTodayPomodoros();
      final todayMinutes = StorageService.getTodayMinutes();
      final now = DateTime.now();
      final statsDate =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      await _channel.invokeMethod('updateWidget', {
        'todayPomodoros': todayPomodoros,
        'todayMinutes': todayMinutes,
        'dailyGoal': settings.dailyGoal,
        'streak': profile.effectiveStreak,
        'statsDate': statsDate,
        'isRunning': isRunning,
        'endTimeMillis': endTimeMillis,
        'readyLabel': l10n.widgetReadyStatus,
        'runningLabel': l10n.widgetRunningStatus,
        'startLabel': l10n.widgetStartBtn,
        'minSuffix': l10n.settingsMinutesShort,
      });
    } catch (_) {}
  }
}
