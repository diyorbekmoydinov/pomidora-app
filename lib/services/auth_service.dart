import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage_service.dart';
import '../models/app_settings.dart';
import '../models/user_profile.dart';
import '../providers/habits_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/task_provider.dart';
import '../providers/timer_provider.dart';
import '../providers/today_stats_provider.dart';
import 'cloud_sync_service.dart';
import 'home_widget_service.dart';
import 'notification_service.dart';

final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
final authSyncingProvider = StateProvider<bool>((ref) => false);

final authServiceProvider = Provider((ref) => AuthService());
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
final authControllerProvider = Provider((ref) => AuthController(ref));

class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  FirebaseAuth? get _safeAuth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> get authStateChanges =>
      _safeAuth?.authStateChanges() ?? Stream<User?>.value(null);
  User? get currentUser => _safeAuth?.currentUser;

  Future<UserCredential?> signInWithGoogle() async {
    final auth = _safeAuth;
    if (auth == null) return null;
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User canceled

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await auth.signInWithCredential(credential);
    } catch (_) {
      // Xato yutiladi — foydalanuvchi bekor qilgan yoki tarmoq muammosi
      return null;
    }
  }

  Future<UserCredential?> signInWithApple() async {
    final auth = _safeAuth;
    if (auth == null) return null;
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      if (appleCredential.identityToken == null) return null;

      final oauthProvider = OAuthProvider('apple.com');
      final credential = oauthProvider.credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      return await auth.signInWithCredential(credential);
    } catch (_) {
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _safeAuth?.signOut();
  }

  Future<bool> _reauthenticate(User user) async {
    try {
      final providerIds = user.providerData.map((p) => p.providerId).toSet();
      if (providerIds.contains('google.com')) {
        final googleUser =
            await _googleSignIn.signInSilently() ?? await _googleSignIn.signIn();
        if (googleUser == null) return false;

        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        await user.reauthenticateWithCredential(credential);
        return true;
      } else if (providerIds.contains('apple.com')) {
        final appleCredential = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
        );
        if (appleCredential.identityToken == null) return false;
        final oauthProvider = OAuthProvider('apple.com');
        final credential = oauthProvider.credential(
          idToken: appleCredential.identityToken,
          accessToken: appleCredential.authorizationCode,
        );
        await user.reauthenticateWithCredential(credential);
        return true;
      } else {
        final lastSignIn = user.metadata.lastSignInTime;
        return lastSignIn != null &&
            DateTime.now().difference(lastSignIn).inMinutes < 5;
      }
    } catch (_) {
      return false;
    }
  }

  /// Akkauntni to'liq o'chirish:
  /// 1. Avval qayta autentifikatsiya (re-authentication) tekshiriladi
  /// 2. Firestore dagi ma'lumotlar va leaderboard yozuvi o'chiriladi
  /// 3. Firebase Auth akkaunt o'chiriladi
  Future<bool> deleteAccount() async {
    try {
      final user = _safeAuth?.currentUser;
      if (user == null) return false;

      // 1. Avval qayta tasdiqlash — muvaffaqiyatsiz bo'lsa bulut ma'lumotlariga tegmaymiz
      final reauthed = await _reauthenticate(user);
      if (!reauthed) return false;

      // 2. Bulutdagi ma'lumotlarni o'chirish
      await CloudSyncService.deleteAllUserData();

      // 3. Firebase Auth akkauntni o'chirish
      await user.delete();

      // 4. Google sessiyasini ham tozalash
      try {
        await _googleSignIn.signOut();
      } catch (_) {}

      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        // Token eskirgan — qayta login kerak
        return false;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}

/// Login, chiqish va akkaunt o'chirish oqimlarini UI hayot siklidan mustaqil boshqaradi.
class AuthController {
  final Ref _ref;

  AuthController(this._ref);

  void _invalidateAllUserProviders() {
    _ref.invalidate(profileProvider);
    _ref.invalidate(settingsProvider);
    _ref.invalidate(taskProvider);
    _ref.invalidate(habitsProvider);
    _ref.invalidate(dailyLogProvider);
    _ref.invalidate(todayGoalProvider);
    _ref.invalidate(todayStatsProvider);
    _ref.invalidate(timerProvider);
  }

  Future<bool> _signInWith(
    Future<UserCredential?> Function(AuthService auth) action,
  ) async {
    _ref.read(authSyncingProvider.notifier).state = true;
    try {
      final cred = await action(_ref.read(authServiceProvider));
      if (cred == null) return false;

      await CloudSyncService.initialSyncOnLogin();
      _invalidateAllUserProviders();
      await _ref.read(profileProvider.notifier).completeOnboarding();
      await NotificationService.rescheduleReminders();
      await HomeWidgetService.syncFromStorage(isRunning: false);
      return true;
    } catch (_) {
      return false;
    } finally {
      _ref.read(authSyncingProvider.notifier).state = false;
    }
  }

  Future<bool> signInWithGoogle() =>
      _signInWith((auth) => auth.signInWithGoogle());

  Future<bool> signInWithApple() =>
      _signInWith((auth) => auth.signInWithApple());

  Future<void> signOut() async {
    _ref.read(authSyncingProvider.notifier).state = true;
    try {
      final currentSettings = _ref.read(settingsProvider);
      _ref.read(timerProvider.notifier).reset();
      await CloudSyncService.backupToCloud();
      await _ref.read(authServiceProvider).signOut();
      await StorageService.clearAllData();
      await StorageService.saveSettings(AppSettings(
        language: currentSettings.language,
        themeMode: currentSettings.themeMode,
      ));
      await StorageService.saveProfile(
        UserProfile(onboardingCompleted: true, isGuest: false),
      );
      await NotificationService.cancelScheduledReminders();
      await HomeWidgetService.syncFromStorage(isRunning: false);
      _invalidateAllUserProviders();
    } finally {
      _ref.read(authSyncingProvider.notifier).state = false;
    }
  }

  Future<bool> deleteAccount() async {
    _ref.read(authSyncingProvider.notifier).state = true;
    try {
      final success = await _ref.read(authServiceProvider).deleteAccount();
      if (success) {
        final currentSettings = _ref.read(settingsProvider);
        _ref.read(timerProvider.notifier).reset();
        await StorageService.clearAllData();
        await StorageService.saveSettings(AppSettings(
          language: currentSettings.language,
          themeMode: currentSettings.themeMode,
        ));
        await StorageService.saveProfile(
          UserProfile(onboardingCompleted: true, isGuest: false),
        );
        await NotificationService.cancelScheduledReminders();
        await HomeWidgetService.syncFromStorage(isRunning: false);
        _invalidateAllUserProviders();
      }
      return success;
    } catch (_) {
      return false;
    } finally {
      _ref.read(authSyncingProvider.notifier).state = false;
    }
  }
}
