import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Android "Bezovta qilmang" (Do Not Disturb) rejimini boshqarish xizmati.
class DndService {
  static const MethodChannel _channel = MethodChannel('uz.pomodorotimer/dnd');
  static int _opId = 0;
  static bool _wantEnabled = false;

  static Future<bool> hasPermission() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return (await _channel.invokeMethod<bool>('hasPermission')) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openPermissionSettings() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      return (await _channel.invokeMethod<bool>('openSettings')) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> enableIfPermitted() async {
    if (kIsWeb || !Platform.isAndroid) return;
    _wantEnabled = true;
    final opId = ++_opId;
    try {
      final ok = (await _channel.invokeMethod<bool>('enableDnd')) ?? false;
      if (ok && (!_wantEnabled || opId != _opId)) {
        await _channel.invokeMethod<bool>('disableDnd');
      }
    } catch (_) {}
  }

  static Future<void> disableIfWasEnabled() async {
    if (kIsWeb || !Platform.isAndroid) return;
    _wantEnabled = false;
    _opId++;
    try {
      await _channel.invokeMethod<bool>('disableDnd');
    } catch (_) {}
  }
}
