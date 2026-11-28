import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/storage_service.dart';
import 'services/notification_service.dart';
import 'app.dart';

/// Eslatmalar tizimini qayta ishga tushirish — sozlamalar o'zgarganda ham chaqiriladi
Future<void> restartReminderSystem() => NotificationService.rescheduleReminders();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase xavfsiz ishga tushirish (xatolik bo'lsa ham ilova qulab tushmaydi)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('⚠️ Firebase initialization error: $e');
  }

  // Faqat portret rejimi
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Status bar stilini qorong'u qilish
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  // Hive lokal bazasini ishga tushirish
  try {
    await StorageService.init();
  } catch (e) {
    debugPrint('⚠️ StorageService init error: $e');
  }

  // Bildirishnomalarni va Timezonelarni xavfsiz ishga tushirish
  try {
    await NotificationService.init();
  } catch (e) {
    debugPrint('⚠️ NotificationService init error: $e');
  }

  // Android va iOS ruxsatlarini so'rash (xavfsiz)
  try {
    await NotificationService.requestPermissions();
  } catch (e) {
    debugPrint('⚠️ requestPermissions error: $e');
  }

  // Eslatmalar tizimini ishga tushirish (ilova yopiq bo'lganda ham ishlashi uchun tizim darajasida rejalashtiriladi)
  try {
    await NotificationService.rescheduleReminders();
  } catch (e) {
    debugPrint('⚠️ NotificationService.rescheduleReminders error: $e');
  }

  runApp(
    const ProviderScope(
      child: PomodoroApp(),
    ),
  );
}