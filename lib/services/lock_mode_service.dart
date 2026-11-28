import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// "Temir intizom" rejimi — telefonni Pomidora ilovasiga qulflaydi.
/// Android: Screen Pinning (startLockTask) + immersive to'liq ekran.
/// iOS / boshqa platformalar: faqat ilova ichidagi qulf (to'liq ekran + Back bloklanadi).
class LockModeService {
  static const MethodChannel _channel =
      MethodChannel('uz.pomodorotimer/lock_mode');

  static bool get _isAndroid => !kIsWeb && Platform.isAndroid;
  static bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Qulfni yoqish (allaqachon qulflangan bo'lsa qayta so'ramaydi)
  static Future<void> enable() async {
    if (_isMobile) {
      try {
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky)
            .timeout(const Duration(seconds: 2));
      } catch (_) {}
    }
    if (!_isAndroid) return;
    try {
      final already = await _channel
              .invokeMethod<bool>('isLocked')
              .timeout(const Duration(seconds: 2)) ??
          false;
      if (!already) {
        await _channel
            .invokeMethod<bool>('startLock')
            .timeout(const Duration(seconds: 2));
      }
    } catch (e) {
      debugPrint('⚠️ LockModeService.enable error: $e');
    }
  }

  /// Qulfni yechish
  static Future<void> disable() async {
    if (_isAndroid) {
      try {
        await _channel
            .invokeMethod<bool>('stopLock')
            .timeout(const Duration(seconds: 2));
      } catch (e) {
        debugPrint('⚠️ LockModeService.disable error: $e');
      }
    }
    if (_isMobile) {
      try {
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)
            .timeout(const Duration(seconds: 2));
      } catch (_) {}
    }
  }

  /// Telefon hozir tizim darajasida qulflanganmi
  static Future<bool> isPinned() async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('isLocked') ?? false;
    } catch (_) {
      return false;
    }
  }
}
