import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'storage_service.dart';
import 'constants.dart';

/// Vibratsiya xizmati — sozlamalardagi `vibrationEnabled` holatini tekshiradi.
class AppHaptics {
  static bool get _isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static bool get isEnabled {
    try {
      return _isMobile && StorageService.loadSettings().vibrationEnabled;
    } catch (_) {
      return false;
    }
  }

  static void light() {
    if (!isEnabled) return;
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static void medium() {
    if (!isEnabled) return;
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static void heavy() {
    if (!isEnabled) return;
    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  static void selection() {
    if (!isEnabled) return;
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
  }
}

/// Ovoz xizmati — timer tugaganda ovoz va fokus fon musiqasini boshqarish.
class SoundService {
  static AudioPlayer? _player;
  static AudioPlayer? _ambientPlayer;
  static Timer? _previewTimer;
  static bool _isAmbientPlaying = false;
  static int _ambientOpId = 0;

  static bool get isAmbientPlaying => _isAmbientPlaying;

  static AudioPlayer get _sfxPlayer => _player ??= AudioPlayer();
  static AudioPlayer get _loopPlayer => _ambientPlayer ??= AudioPlayer();

  static const Map<TimerSound, String> _soundFiles = {
    TimerSound.bell: 'sounds/bell.wav',
    TimerSound.chime: 'sounds/chime.wav',
    TimerSound.digital: 'sounds/digital.wav',
    TimerSound.soft: 'sounds/soft.wav',
  };

  static const Map<AmbientSound, String> _ambientFiles = {
    AmbientSound.lofi: 'sounds/ambient_lofi.wav',
    AmbientSound.rain: 'sounds/ambient_rain.wav',
    AmbientSound.forest: 'sounds/ambient_forest.wav',
    AmbientSound.cafe: 'sounds/ambient_cafe.wav',
    AmbientSound.whiteNoise: 'sounds/ambient_whitenoise.wav',
  };

  /// Timer tugaganda ovoz chiqarish
  static Future<void> playTimerComplete() async {
    final settings = StorageService.loadSettings();
    if (!settings.soundEnabled) return;

    final soundFile = _soundFiles[settings.selectedSound];
    if (soundFile == null) return;

    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(soundFile));
    } catch (_) {}
  }

  /// Ovozni sinab ko'rish (sozlamalarda)
  static Future<void> previewSound(TimerSound sound) async {
    final soundFile = _soundFiles[sound];
    if (soundFile == null) return;

    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(soundFile));
    } catch (_) {}
  }

  /// Fokus paytida uzluksiz fon ovozini yoqish
  static Future<void> playAmbient(AmbientSound sound, {double? volume}) async {
    _previewTimer?.cancel();
    final opId = ++_ambientOpId;
    if (sound == AmbientSound.none) {
      await stopAmbient();
      return;
    }
    final soundFile = _ambientFiles[sound];
    if (soundFile == null) return;
    final targetVolume = (volume ?? _savedAmbientVolume()).clamp(0.0, 1.0);
    try {
      await _loopPlayer.stop();
      if (opId != _ambientOpId) return;
      await _loopPlayer.setReleaseMode(ReleaseMode.loop);
      if (opId != _ambientOpId) return;
      await _loopPlayer.play(AssetSource(soundFile), volume: targetVolume);
      if (opId == _ambientOpId) {
        _isAmbientPlaying = true;
      } else {
        await _loopPlayer.stop();
        _isAmbientPlaying = false;
      }
    } catch (_) {
      _isAmbientPlaying = false;
    }
  }

  /// Taymer ishlamayotganda fon ovozini 3 soniya eshittirib ko'rsatish
  static Future<void> previewAmbient(AmbientSound sound, {double? volume}) async {
    _previewTimer?.cancel();
    final opId = ++_ambientOpId;
    if (sound == AmbientSound.none) {
      await stopAmbient();
      return;
    }
    final soundFile = _ambientFiles[sound];
    if (soundFile == null) return;
    final targetVolume = (volume ?? _savedAmbientVolume()).clamp(0.0, 1.0);
    try {
      await _loopPlayer.stop();
      if (opId != _ambientOpId) return;
      await _loopPlayer.setReleaseMode(ReleaseMode.loop);
      if (opId != _ambientOpId) return;
      await _loopPlayer.play(AssetSource(soundFile), volume: targetVolume);
      if (opId != _ambientOpId) {
        await _loopPlayer.stop();
        _isAmbientPlaying = false;
        return;
      }
      _isAmbientPlaying = true;
      _previewTimer = Timer(const Duration(seconds: 3), () {
        if (opId == _ambientOpId) {
          stopAmbient();
        }
      });
    } catch (_) {
      _isAmbientPlaying = false;
    }
  }

  /// Fon musiqasi ovoz balandligini jonli yangilash
  static Future<void> setAmbientVolume(double volume) async {
    if (_ambientPlayer == null) return;
    try {
      await _ambientPlayer!.setVolume(volume.clamp(0.0, 1.0));
    } catch (_) {}
  }

  static double _savedAmbientVolume() {
    try {
      return StorageService.loadSettings().ambientVolume;
    } catch (_) {
      return 0.45;
    }
  }

  static Future<void> stopAmbient() async {
    _previewTimer?.cancel();
    _ambientOpId++;
    _isAmbientPlaying = false;
    if (_ambientPlayer == null) return;
    try {
      await _ambientPlayer!.stop();
    } catch (_) {}
  }

  static void dispose() {
    _previewTimer?.cancel();
    _ambientOpId++;
    _isAmbientPlaying = false;
    _player?.dispose();
    _ambientPlayer?.dispose();
    _player = null;
    _ambientPlayer = null;
  }
}
