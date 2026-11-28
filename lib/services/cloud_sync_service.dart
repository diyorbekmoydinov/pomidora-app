import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../core/storage_service.dart';

class CloudSyncService {
  static FirebaseFirestore? get _safeFirestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  static FirebaseAuth? get _safeAuth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  /// Tizimga yangi kirganda chaqiriladi.
  /// Bulutda ma'lumot bo'lsa lokal (masalan mehmon) ma'lumot bilan yo'qotishsiz birlashtiradi
  /// va yangilangan holatni bulutga saqlaydi.
  static Future<void> initialSyncOnLogin() async {
    final user = _safeAuth?.currentUser;
    final firestore = _safeFirestore;
    if (user == null || firestore == null) return;

    try {
      final doc = await firestore.collection('users').doc(user.uid).get();

      if (doc.exists && doc.data() != null) {
        final cloudData = doc.data()!;
        await StorageService.importAllData(cloudData);
        await backupToCloud();
        debugPrint('✅ CloudSync: Ma\'lumotlar bulut bilan birlashtirildi!');
      } else {
        await backupToCloud();
        debugPrint('✅ CloudSync: Yangi hisob yaratildi va lokal ma\'lumotlar saqlandi!');
      }
    } catch (e) {
      debugPrint('⚠️ CloudSync Error (initialSync): $e');
    }
  }

  /// Hozirgi barcha Hive ma'lumotlarini bulutga to'liq saqlaydi.
  /// Merge emas, to'liq set ishlatiladi — o'chirilgan vazifa/odatlar bulutdan ham o'chadi.
  static Future<void> backupToCloud() async {
    final user = _safeAuth?.currentUser;
    final firestore = _safeFirestore;
    if (user == null || firestore == null) return;

    try {
      final data = StorageService.exportAllData();
      data['lastSyncedAt'] = FieldValue.serverTimestamp();
      data['userEmail'] = user.email;

      await firestore.collection('users').doc(user.uid).set(data);
      debugPrint('✅ CloudSync: Ma\'lumotlar bulutga saqlandi');
    } catch (e) {
      debugPrint('⚠️ CloudSync Error (backup): $e');
    }
  }

  /// Foydalanuvchining Firestore dagi barcha ma'lumotlarini o'chirish.
  static Future<void> deleteAllUserData() async {
    final user = _safeAuth?.currentUser;
    final firestore = _safeFirestore;
    if (user == null) return;
    if (firestore == null) {
      throw StateError('Firestore unavailable');
    }
    try {
      await firestore.collection('users').doc(user.uid).delete();
      try {
        await firestore.collection('leaderboard').doc(user.uid).delete();
      } catch (e) {
        debugPrint('⚠️ CloudSync Error (deleteLeaderboard): $e');
      }
      debugPrint('✅ CloudSync: Foydalanuvchi ma\'lumotlari bulutdan o\'chirildi');
    } catch (e) {
      debugPrint('⚠️ CloudSync Error (deleteUserData): $e');
      rethrow;
    }
  }
}
