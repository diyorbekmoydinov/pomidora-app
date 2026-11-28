import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants.dart';
import '../core/storage_service.dart';
import '../models/virtual_plant.dart';

class LeaderboardEntry {
  final String id;
  final String name;
  final String friendCode;
  final int weeklyPomodoros;
  final int totalPomodoros;
  final int currentStreak;
  final String plantEmoji;
  final bool isCurrentUser;
  final bool isDemo;

  const LeaderboardEntry({
    required this.id,
    required this.name,
    required this.friendCode,
    required this.weeklyPomodoros,
    required this.totalPomodoros,
    required this.currentStreak,
    required this.plantEmoji,
    this.isCurrentUser = false,
    this.isDemo = false,
  });
}

/// Do'stlar va haftalik raqobat reytingi xizmati (Firestore + offline zaxira).
class LeaderboardService {
  static const String _friendCodeKey = 'my_friend_code';
  static const String _friendCodesListKey = 'saved_friend_codes';
  static const String _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static Box get _settingsBox => Hive.box('settings');

  /// Joriy hafta uchun yagona kalit (Dushanba sanasi YYYY-MM-DD formatida)
  static String currentWeekKey([DateTime? date]) {
    final target = date ?? DateTime.now();
    final monday = DateTime(
      target.year,
      target.month,
      target.day - (target.weekday - 1),
    );
    return '${monday.year}-${monday.month.toString().padLeft(2, '0')}-${monday.day.toString().padLeft(2, '0')}';
  }

  static int _effectiveWeeklyPomodoros(Map<String, dynamic> d, String weekKey) {
    final raw = (d['weeklyPomodoros'] as num?)?.toInt() ?? 0;
    final storedWeek = d['weekKey'];
    if (storedWeek is String && storedWeek.isNotEmpty) {
      return storedWeek == weekKey ? raw : 0;
    }
    final updatedAt = d['updatedAt'];
    if (updatedAt is Timestamp) {
      if (DateTime.now().difference(updatedAt.toDate()).inDays >= 7) {
        return 0;
      }
    }
    return raw;
  }

  /// Foydalanuvchi uchun noyob do'st kodini oladi yoki yaratadi (masalan: POM-7X9K2M)
  static String getOrCreateFriendCode() {
    final existing = _settingsBox.get(_friendCodeKey) as String?;
    if (existing != null && existing.isNotEmpty) return existing;

    final Random rng;
    Random secureOrFallback;
    try {
      secureOrFallback = Random.secure();
    } catch (_) {
      secureOrFallback = Random();
    }
    rng = secureOrFallback;

    final buf = StringBuffer('POM-');
    for (int i = 0; i < 6; i++) {
      buf.write(_codeChars[rng.nextInt(_codeChars.length)]);
    }
    final code = buf.toString();
    _settingsBox.put(_friendCodeKey, code);
    return code;
  }

  static List<String> getSavedFriendCodes() {
    final raw = _settingsBox.get(_friendCodesListKey) as List?;
    return raw?.map((e) => e.toString().toUpperCase()).toList() ?? [];
  }

  static Future<void> removeFriendCode(String code) async {
    final list = getSavedFriendCodes()
      ..removeWhere((c) => c == code.toUpperCase());
    await _settingsBox.put(_friendCodesListKey, list);
  }

  static User? _safeCurrentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  static int getMyWeeklyPomodoros() {
    final daysSinceMonday = DateTime.now().weekday;
    final week = StorageService.getStatsForDays(daysSinceMonday);
    return week.fold<int>(
      0,
      (s, d) => s + ((d['pomodoroCount'] as num?)?.toInt() ?? 0),
    );
  }

  static LeaderboardEntry buildMyEntry({String fallbackName = 'You'}) {
    final profile = StorageService.loadProfile();
    final plant = allVirtualPlants.firstWhere(
      (p) => p.id == profile.selectedPlantId,
      orElse: () => allVirtualPlants.first,
    );
    final user = _safeCurrentUser();
    final displayName = profile.name.trim().isNotEmpty
        ? profile.name.trim()
        : (user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : fallbackName);

    return LeaderboardEntry(
      id: user?.uid ?? 'local_me',
      name: displayName,
      friendCode: getOrCreateFriendCode(),
      weeklyPomodoros: getMyWeeklyPomodoros(),
      totalPomodoros: profile.totalPomodoros,
      currentStreak: profile.effectiveStreak,
      plantEmoji: plant.emoji,
      isCurrentUser: true,
    );
  }

  static Future<void> syncMyStats({String fallbackName = 'Focus Master'}) async {
    final user = _safeCurrentUser();
    if (user == null) return;
    try {
      final me = buildMyEntry(fallbackName: fallbackName);
      await FirebaseFirestore.instance
          .collection('leaderboard')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'name': me.name,
        'friendCode': me.friendCode,
        'weekKey': currentWeekKey(),
        'weeklyPomodoros': me.weeklyPomodoros,
        'totalPomodoros': me.totalPomodoros,
        'currentStreak': me.currentStreak,
        'plantEmoji': me.plantEmoji,
        'level': getLevelForPomodoros(me.totalPomodoros).level,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('⚠️ Leaderboard sync error: $e');
    }
  }

  /// Umumiy reytingni yuklash (tizimga kirgan bo'lsa Firestore dan, aks holda motivatsion lokal liga).
  static Future<({List<LeaderboardEntry> entries, bool isCloudLive})>
      fetchGlobalLeaderboard({String fallbackName = 'Focus Master'}) async {
    final me = buildMyEntry(fallbackName: fallbackName);
    final user = _safeCurrentUser();
    final weekKey = currentWeekKey();

    if (user != null) {
      try {
        await syncMyStats(fallbackName: fallbackName);
        QuerySnapshot<Map<String, dynamic>> snap;
        try {
          snap = await FirebaseFirestore.instance
              .collection('leaderboard')
              .where('weekKey', isEqualTo: weekKey)
              .orderBy('weeklyPomodoros', descending: true)
              .limit(30)
              .get();
        } on FirebaseException {
          snap = await FirebaseFirestore.instance
              .collection('leaderboard')
              .orderBy('weeklyPomodoros', descending: true)
              .limit(50)
              .get();
        }

        final entries = snap.docs.map((doc) {
          final d = doc.data();
          final uid = doc.id;
          return LeaderboardEntry(
            id: uid,
            name: (d['name'] as String?) ?? fallbackName,
            friendCode: (d['friendCode'] as String?) ?? '',
            weeklyPomodoros: _effectiveWeeklyPomodoros(d, weekKey),
            totalPomodoros: (d['totalPomodoros'] as num?)?.toInt() ?? 0,
            currentStreak: (d['currentStreak'] as num?)?.toInt() ?? 0,
            plantEmoji: (d['plantEmoji'] as String?) ?? '🌱',
            isCurrentUser: uid == user.uid,
          );
        }).toList();

        if (!entries.any((e) => e.isCurrentUser)) {
          entries.add(me);
        }
        entries.sort((a, b) => b.weeklyPomodoros.compareTo(a.weeklyPomodoros));
        return (entries: entries, isCloudLive: true);
      } catch (e) {
        debugPrint('⚠️ Global leaderboard load error: $e');
      }
    }

    // Mehmon yoki offline holatda motivatsion liga (foydalanuvchining real natijalari bilan)
    final demoRivals = [
      const LeaderboardEntry(
        id: 'demo_1',
        name: 'Azizbek T.',
        friendCode: 'POM-1024',
        weeklyPomodoros: 28,
        totalPomodoros: 340,
        currentStreak: 19,
        plantEmoji: '🌳',
        isDemo: true,
      ),
      const LeaderboardEntry(
        id: 'demo_2',
        name: 'Madina K.',
        friendCode: 'POM-2381',
        weeklyPomodoros: 21,
        totalPomodoros: 210,
        currentStreak: 12,
        plantEmoji: '🌹',
        isDemo: true,
      ),
      const LeaderboardEntry(
        id: 'demo_3',
        name: 'Sardor M.',
        friendCode: 'POM-3195',
        weeklyPomodoros: 14,
        totalPomodoros: 125,
        currentStreak: 7,
        plantEmoji: '🌲',
        isDemo: true,
      ),
      const LeaderboardEntry(
        id: 'demo_4',
        name: 'Nilufar R.',
        friendCode: 'POM-4410',
        weeklyPomodoros: 8,
        totalPomodoros: 64,
        currentStreak: 4,
        plantEmoji: '🌵',
        isDemo: true,
      ),
      const LeaderboardEntry(
        id: 'demo_5',
        name: 'Jasur A.',
        friendCode: 'POM-5702',
        weeklyPomodoros: 3,
        totalPomodoros: 18,
        currentStreak: 2,
        plantEmoji: '🌿',
        isDemo: true,
      ),
    ];

    final all = [me, ...demoRivals]
      ..sort((a, b) => b.weeklyPomodoros.compareTo(a.weeklyPomodoros));
    return (entries: all, isCloudLive: false);
  }

  /// Do'st kodini qo'shish (Firestore da tekshiradi)
  static Future<bool> addFriendByCode(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty || code == getOrCreateFriendCode()) return false;

    final saved = getSavedFriendCodes();
    if (saved.contains(code)) return true;

    final user = _safeCurrentUser();
    if (user == null) return false;

    try {
      final snap = await FirebaseFirestore.instance
          .collection('leaderboard')
          .where('friendCode', isEqualTo: code)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return false;

      saved.add(code);
      await _settingsBox.put(_friendCodesListKey, saved);
      return true;
    } catch (e) {
      debugPrint('⚠️ Add friend error: $e');
      return false;
    }
  }

  /// Do'stlar ro'yxatini yuklash
  static Future<List<LeaderboardEntry>> fetchFriendsLeaderboard({
    String fallbackName = 'Focus Master',
  }) async {
    final me = buildMyEntry(fallbackName: fallbackName);
    final codes = getSavedFriendCodes();
    if (codes.isEmpty || _safeCurrentUser() == null) {
      return [me];
    }

    final result = <LeaderboardEntry>[me];
    final weekKey = currentWeekKey();
    try {
      // Firestore whereIn 10 tagacha bo'laklab olinadi
      for (int i = 0; i < codes.length; i += 10) {
        final chunk = codes.sublist(i, (i + 10 > codes.length) ? codes.length : i + 10);
        final snap = await FirebaseFirestore.instance
            .collection('leaderboard')
            .where('friendCode', whereIn: chunk)
            .get();
        for (final doc in snap.docs) {
          final d = doc.data();
          if (doc.id == me.id) continue;
          result.add(
            LeaderboardEntry(
              id: doc.id,
              name: (d['name'] as String?) ?? fallbackName,
              friendCode: (d['friendCode'] as String?) ?? '',
              weeklyPomodoros: _effectiveWeeklyPomodoros(d, weekKey),
              totalPomodoros: (d['totalPomodoros'] as num?)?.toInt() ?? 0,
              currentStreak: (d['currentStreak'] as num?)?.toInt() ?? 0,
              plantEmoji: (d['plantEmoji'] as String?) ?? '🌱',
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('⚠️ Friends load error: $e');
    }

    result.sort((a, b) => b.weeklyPomodoros.compareTo(a.weeklyPomodoros));
    return result;
  }
}
