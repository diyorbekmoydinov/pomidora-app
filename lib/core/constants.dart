import 'package:flutter/material.dart';
import 'l10n.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// RANGLAR (COLORS)
// ═══════════════════════════════════════════════════════════════════════════════

class AppColors {
  AppColors._();

  // ── Dark Theme ──
  static const darkBg = Color(0xFF000000); // OLED Black
  static const darkSurface = Color(0xFF0C0C0C);
  static const darkCard = Color(0xFF141414);
  static const darkCardElevated = Color(0xFF1F1F1F);
  static const darkNavBar = Color(0xFF000000);
  static const darkDivider = Color(0xFF262626);

  // ── Light Theme ──
  static const lightBg = Color(0xFFF9FAFB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFF3F4F6);
  static const lightCardElevated = Color(0xFFE5E7EB);
  static const lightNavBar = Color(0xFFFFFFFF);
  static const lightDivider = Color(0xFFE5E7EB);

  // ── Primary Palette ──
  static const primary = Color(0xFFFF3B30); // Premium Red
  static const primaryLight = Color(0xFFFF6961);
  static const primaryDark = Color(0xFFD70015);
  static const primarySurface = Color(0xFF4A0008);

  // ── Focus Mode Gradient ──
  static const focusStart = Color(0xFFFF416C);
  static const focusEnd = Color(0xFFFF4B2B);
  static const focusGlow = Color(0xFFFF416C);

  // ── Short Break Gradient ──
  static const shortBreakStart = Color(0xFF00C6FF);
  static const shortBreakEnd = Color(0xFF0072FF);
  static const shortBreakGlow = Color(0xFF0072FF);

  // ── Long Break Gradient ──
  static const longBreakStart = Color(0xFF11998E);
  static const longBreakEnd = Color(0xFF38EF7D);
  static const longBreakGlow = Color(0xFF11998E);

  // ── Text Dark ──
  static const darkTextPrimary = Color(0xFFF8FAFC);
  static const darkTextSecondary = Color(0xFFFF8A80);
  static const darkTextMuted = Color(0xFF64648C);
  static const darkTextHint = Color(0xFF4A4A6A);

  // ── Text Light ──
  static const lightTextPrimary = Color(0xFF1E1E2E);
  static const lightTextSecondary = Color(0xFF4F46E5);
  static const lightTextMuted = Color(0xFF94949E);
  static const lightTextHint = Color(0xFFB0B0BE);

  // ── Status ──
  static const success = Color(0xFF10B981);
  static const successLight = Color(0xFF34D399);
  static const warning = Color(0xFFF59E0B);
  static const warningLight = Color(0xFFFBBF24);
  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFF87171);

  // ── Category Colors ──
  static const categoryStudy = Color(0xFF6366F1);
  static const categoryCoding = Color(0xFF06B6D4);
  static const categoryWriting = Color(0xFFF59E0B);
  static const categoryCreative = Color(0xFFEC4899);
  static const categoryHomework = Color(0xFF10B981);
  static const categoryOther = Color(0xFF8B5CF6);

  // ── Gradients ──
  static const focusGradient = LinearGradient(
    colors: [focusStart, focusEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const shortBreakGradient = LinearGradient(
    colors: [shortBreakStart, shortBreakEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const longBreakGradient = LinearGradient(
    colors: [longBreakStart, longBreakEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
// TIMER REJIMI (TIMER MODE)
// ═══════════════════════════════════════════════════════════════════════════════

enum TimerMode { focus, shortBreak, longBreak }

extension TimerModeExt on TimerMode {
  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case TimerMode.focus:
        return l10n.timerModeFocus;
      case TimerMode.shortBreak:
        return l10n.timerModeShortBreak;
      case TimerMode.longBreak:
        return l10n.timerModeLongBreak;
    }
  }

  String get sysName {
    switch (this) {
      case TimerMode.focus:
        return 'DIQQAT';
      case TimerMode.shortBreak:
        return 'QISQA DAM';
      case TimerMode.longBreak:
        return 'UZOQ DAM';
    }
  }

  String get emoji {
    switch (this) {
      case TimerMode.focus:
        return '🎯';
      case TimerMode.shortBreak:
        return '☕';
      case TimerMode.longBreak:
        return '🌿';
    }
  }

  Color get startColor {
    switch (this) {
      case TimerMode.focus:
        return AppColors.focusStart;
      case TimerMode.shortBreak:
        return AppColors.shortBreakStart;
      case TimerMode.longBreak:
        return AppColors.longBreakStart;
    }
  }

  Color get endColor {
    switch (this) {
      case TimerMode.focus:
        return AppColors.focusEnd;
      case TimerMode.shortBreak:
        return AppColors.shortBreakEnd;
      case TimerMode.longBreak:
        return AppColors.longBreakEnd;
    }
  }

  Color get glowColor {
    switch (this) {
      case TimerMode.focus:
        return AppColors.focusGlow;
      case TimerMode.shortBreak:
        return AppColors.shortBreakGlow;
      case TimerMode.longBreak:
        return AppColors.longBreakGlow;
    }
  }

  LinearGradient get gradient {
    switch (this) {
      case TimerMode.focus:
        return AppColors.focusGradient;
      case TimerMode.shortBreak:
        return AppColors.shortBreakGradient;
      case TimerMode.longBreak:
        return AppColors.longBreakGradient;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// OVOZ TURLARI (TIMER SOUNDS)
// ═══════════════════════════════════════════════════════════════════════════════

enum TimerSound { bell, chime, digital, soft }

extension TimerSoundExt on TimerSound {
  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case TimerSound.bell: return l10n.soundBell;
      case TimerSound.chime: return l10n.soundChime;
      case TimerSound.digital: return l10n.soundDigital;
      case TimerSound.soft: return l10n.soundSoft;
    }
  }

  String get emoji {
    switch (this) {
      case TimerSound.bell:
        return '🔔';
      case TimerSound.chime:
        return '🎵';
      case TimerSound.digital:
        return '📟';
      case TimerSound.soft:
        return '🍃';
    }
  }

  int get storageIndex => index;

  static TimerSound fromIndex(int index) {
    if (index >= 0 && index < TimerSound.values.length) {
      return TimerSound.values[index];
    }
    return TimerSound.bell;
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// AMBIENT SOUNDS (Fokus fon musiqasi)
// ═══════════════════════════════════════════════════════════════════════════════

enum AmbientSound { none, rain, forest, cafe, whiteNoise, lofi }

extension AmbientSoundExt on AmbientSound {
  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case AmbientSound.none: return l10n.ambientNone;
      case AmbientSound.lofi: return l10n.ambientLofi;
      case AmbientSound.rain: return l10n.ambientRain;
      case AmbientSound.forest: return l10n.ambientForest;
      case AmbientSound.cafe: return l10n.ambientCafe;
      case AmbientSound.whiteNoise: return l10n.ambientWhiteNoise;
    }
  }

  String get emoji {
    switch (this) {
      case AmbientSound.none:
        return '🔇';
      case AmbientSound.lofi:
        return '🎧';
      case AmbientSound.rain:
        return '🌧️';
      case AmbientSound.forest:
        return '🌲';
      case AmbientSound.cafe:
        return '☕';
      case AmbientSound.whiteNoise:
        return '📻';
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// KATEGORIYALAR (CATEGORIES)
// ═══════════════════════════════════════════════════════════════════════════════

enum TaskPriority { low, medium, high }

extension TaskPriorityExt on TaskPriority {
  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case TaskPriority.low: return l10n.taskPriorityLow;
      case TaskPriority.medium: return l10n.taskPriorityMedium;
      case TaskPriority.high: return l10n.taskPriorityHigh;
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.low:
        return AppColors.success;
      case TaskPriority.medium:
        return AppColors.warning;
      case TaskPriority.high:
        return AppColors.error;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════

enum TaskCategory {
  study,
  coding,
  writing,
  creative,
  homework,
  other,
  work,
  sport,
}

extension TaskCategoryExt on TaskCategory {
  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case TaskCategory.study: return l10n.catStudy;
      case TaskCategory.coding: return l10n.catCoding;
      case TaskCategory.writing: return l10n.catWriting;
      case TaskCategory.creative: return l10n.catCreative;
      case TaskCategory.homework: return l10n.catHomework;
      case TaskCategory.other: return l10n.catOther;
      case TaskCategory.work: return l10n.catWork;
      case TaskCategory.sport: return l10n.catSport;
    }
  }

  String get emoji {
    switch (this) {
      case TaskCategory.study:
        return '📚';
      case TaskCategory.coding:
        return '💻';
      case TaskCategory.writing:
        return '📝';
      case TaskCategory.creative:
        return '🎨';
      case TaskCategory.homework:
        return '📖';
      case TaskCategory.other:
        return '📌';
      case TaskCategory.work:
        return '💼';
      case TaskCategory.sport:
        return '🏋️';
    }
  }

  Color get color {
    switch (this) {
      case TaskCategory.study:
        return AppColors.categoryStudy;
      case TaskCategory.coding:
        return AppColors.categoryCoding;
      case TaskCategory.writing:
        return AppColors.categoryWriting;
      case TaskCategory.creative:
        return AppColors.categoryCreative;
      case TaskCategory.homework:
        return AppColors.categoryHomework;
      case TaskCategory.other:
        return AppColors.categoryOther;
      case TaskCategory.work:
        return const Color(0xFF3B82F6);
      case TaskCategory.sport:
        return const Color(0xFFF97316);
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// MOTIVATSION IBORALAR
// ═══════════════════════════════════════════════════════════════════════════════

const List<String> motivationalQuotes = [
  "Kichik qadamlar katta natijalarga olib boradi 🚀",
  "Bugungi mehnat — ertangi muvaffaqiyat 💪",
  "Diqqatingiz — eng kuchli qurolingiz 🎯",
  "Har bir pomodoro — yangi imkoniyat 🍅",
  "Sabr bilan g'oyib bo'lmas hech narsa 🌟",
  "Maqsadga bir qadam yaqinroqsiz ✨",
  "Vaqtingizni to'g'ri sarflang, natija ko'rasiz 📈",
  "Hozir boshlang, keyin emas ⚡",
  "Sizning potentsialingiz chegarasiz 🌊",
  "Dam olish ham muvaffaqiyatning bir qismi ☕",
  "Fokus qiling — natijalar o'zi keladi 🔥",
  "Bugun o'rganganingiz — ertangi kuchingiz 📚",
  "Izchillik — muvaffaqiyat kaliti 🔑",
  "Har bir daqiqa muhim 🕐",
  "Siz qila olasiz! 💎",
  "Muvaffaqiyat — har kuni bir oz harakat qilish 🏆",
  "Intizom — ozodlikka yo'l 🛤️",
  "Kichik odatlar hayotni o'zgartiradi 🔄",
  "Bilim — eng kuchli qurol 🗡️",
  "Qiyinchiliklar sizni kuchli qiladi 💪",
  "Sabr — eng go'zal fazilatlardan biri 🌸",
  "O'zingizga ishoning — siz kuchli insonsiz 🦁",
  "Har bir yangi kun — yangi imkoniyat 🌅",
  "Maqsad qo'ying va unga erishishga intiling 🎯",
  "Vaqt — eng qimmatli boyligingiz ⏳",
  "Kamolot — har kungi qadam bilan keladi 🪜",
  "O'rganish to'xtamasligi kerak 📖",
  "Qo'rqmang — hatto kichik qadam ham muhim 👣",
  "Sizning sa'y-harakatingiz bejiz ketmaydi 🌻",
  "Bugun ekkan urug' — ertangi hosil 🌾",
  "Fikrlaring — kelajagindir 🧠",
  "Intizomli inson — erkin inson 🕊️",
  "Dam oling, lekin to'xtamang ⏸️",
  "Hammasi miyada boshlanadi 🧩",
  "Tayyorgarlik — muvaffaqiyatning yarmi 📋",
  "O'z-o'zini enggan — eng kuchli 🏋️",
  "Yangilik yaratish uchun eski odatlarni o'zgartiring 🔧",
  "Sabrli bo'ling, natija keladi 🌈",
  "Har bir kishi — o'z taqdirining me'mori 🏗️",
  "Bugun yaxshi bo'lish uchun harakat qiling 🌟",
];

// ═══════════════════════════════════════════════════════════════════════════════
// KUNLIK MASLAHATLAR (DAILY TIPS)
// ═══════════════════════════════════════════════════════════════════════════════

class DailyTip {
  final String title;
  final String description;
  final String emoji;
  final String category;

  const DailyTip({
    required this.title,
    required this.description,
    required this.emoji,
    required this.category,
  });
}

const List<DailyTip> allDailyTips = [
  // Fokus
  DailyTip(
    title: 'Telefon chetda',
    description: 'Fokus vaqtida telefoningizni boshqa xonaga qo\'ying yoki "Bezovta qilmang" rejimini yoqing.',
    emoji: '📵',
    category: 'Fokus',
  ),
  DailyTip(
    title: '2 daqiqalik qoida',
    description: 'Agar vazifa 2 daqiqadan kam vaqt olsa, darhol bajaring. Kechikmang!',
    emoji: '⏱️',
    category: 'Samaradorlik',
  ),
  DailyTip(
    title: 'Bitta vazifaga e\'tibor',
    description: 'Ko\'p vazifani bir vaqtda qilish 40% gacha samaradorlikni kamaytiradi.',
    emoji: '🎯',
    category: 'Fokus',
  ),
  DailyTip(
    title: 'Suv ichishni unutmang',
    description: 'Suvsizlanish miyaning ishlashini 30% gacha pasaytiradi. Har 30 daqiqada suv iching.',
    emoji: '💧',
    category: 'Salomatlik',
  ),
  DailyTip(
    title: '20-20-20 qoidasi',
    description: 'Har 20 daqiqada, 20 soniya, 20 fut (6m) masofadagi narsaga qarang — ko\'zlaringiz uchun.',
    emoji: '👁️',
    category: 'Salomatlik',
  ),
  DailyTip(
    title: 'Ertalab eng qiyin ish',
    description: '"Qurbaqani tushlik qildan oldin ye" — eng qiyin vazifani kunning boshida bajaring.',
    emoji: '🐸',
    category: 'Samaradorlik',
  ),
  DailyTip(
    title: 'Uyqu muhim',
    description: '7-8 soat uyqu xotira mustahkamlash va kreativlikni 2-3 baravar oshiradi.',
    emoji: '😴',
    category: 'Salomatlik',
  ),
  DailyTip(
    title: 'Piyoda yuring',
    description: 'Kuniga 30 daqiqa piyoda yurish kreativlikni 60% oshirishi isbotlangan (Stanford tadqiqoti).',
    emoji: '🚶',
    category: 'Salomatlik',
  ),
  DailyTip(
    title: 'Pomodoro Texnikasi',
    description: 'Francesco Cirillo 1980-yillarda universitetda oshxona taymeridan foydalanib bu texnikani ixtiro qilgan.',
    emoji: '🍅',
    category: 'Bilim',
  ),
  DailyTip(
    title: 'Flow holati',
    description: 'Chuqur diqqat holati (flow state) 15-20 daqiqadan keyin boshlanadi. Uzmang!',
    emoji: '🌊',
    category: 'Fokus',
  ),
  DailyTip(
    title: 'Meditatsiya foydasi',
    description: 'Kuniga 10 daqiqa meditatsiya stress, xavotir va tashvishni 40% kamaytiradi.',
    emoji: '🧘',
    category: 'Salomatlik',
  ),
  DailyTip(
    title: 'To\'g\'ri ovqatlaning',
    description: 'Mevalar, yong\'oqlar va baliq yeyish miyaning ishlashini yaxshilaydi.',
    emoji: '🥗',
    category: 'Salomatlik',
  ),
  DailyTip(
    title: 'Reja tuzing',
    description: 'Kechqurun ertangi kunning rejasini yozing. Tayyor reja bilan 25% samaraliroq ishlaysiz.',
    emoji: '📋',
    category: 'Samaradorlik',
  ),
  DailyTip(
    title: 'Musiqa tanlang',
    description: 'So\'zsiz instrumental musiqa fokusni oshiradi. Lo-fi, classical yoki tabiat ovozlarini sinang.',
    emoji: '🎵',
    category: 'Fokus',
  ),
  DailyTip(
    title: 'Minnatdorchilik',
    description: 'Har kuni 3 ta narsa uchun minnatdor bo\'ling — bu xursandlik hormonini 25% oshiradi.',
    emoji: '🙏',
    category: 'Ruhiy salomatlik',
  ),
  DailyTip(
    title: 'Jismoniy mashq',
    description: 'Haftada 3 marta 30 daqiqa jismoniy mashq miyaga qon oqimini oshirib, xotirani yaxshilaydi.',
    emoji: '🏃',
    category: 'Salomatlik',
  ),
];

DailyTip getTodaysTip() {
  final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
  return allDailyTips[dayOfYear % allDailyTips.length];
}

// ═══════════════════════════════════════════════════════════════════════════════
// YUTUQLAR (ACHIEVEMENTS)
// ═══════════════════════════════════════════════════════════════════════════════

enum AchievementType { streak, totalPomodoros, totalHours, dailyPomodoros, tasksCompleted }

class Achievement {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final int requirement;
  final AchievementType type;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.requirement,
    required this.type,
  });

  String getName(AppLocalizations l10n) {
    if (l10n.lang == AppLanguage.uz) return name;
    const ru = {
      'first_step': 'Первый шаг',
      'getting_started': 'Начинающий',
      'half_century': 'Полсотни',
      'on_fire': 'В огне',
      'flow_state': 'Состояние потока',
      'two_weeks': 'Две недели',
      'lightning': 'Молния',
      'superhero': 'Супергерой',
      'sharp_shooter': 'Меткий стрелок',
      'task_master': 'Мастер задач',
      'centurion': 'Сотня помидоро',
      'ten_hours': '10 часов фокуса',
      'fifty_hours': '50 часов фокуса',
      'diamond': 'Алмаз',
      'mountain': 'Вершина',
      'star': 'Звезда',
      'king': 'Король',
      'legend': 'Легенда',
    };
    const en = {
      'first_step': 'First Step',
      'getting_started': 'Getting Started',
      'half_century': 'Half Century',
      'on_fire': 'On Fire',
      'flow_state': 'Flow State',
      'two_weeks': 'Two Weeks',
      'lightning': 'Lightning',
      'superhero': 'Superhero',
      'sharp_shooter': 'Sharpshooter',
      'task_master': 'Task Master',
      'centurion': 'Centurion',
      'ten_hours': '10 Hours Focus',
      'fifty_hours': '50 Hours Focus',
      'diamond': 'Diamond',
      'mountain': 'Summit',
      'star': 'Star',
      'king': 'King',
      'legend': 'Legend',
    };
    return l10n.lang == AppLanguage.ru ? (ru[id] ?? name) : (en[id] ?? name);
  }

  String getDescription(AppLocalizations l10n) {
    if (l10n.lang == AppLanguage.uz) return description;
    switch (type) {
      case AchievementType.totalPomodoros:
        return l10n.lang == AppLanguage.ru
            ? 'Выполнено $requirement помидоро!'
            : 'Completed $requirement pomodoros!';
      case AchievementType.streak:
        return l10n.lang == AppLanguage.ru
            ? 'Серия из $requirement дней подряд!'
            : '$requirement-day streak!';
      case AchievementType.totalHours:
        return l10n.lang == AppLanguage.ru
            ? 'Всего $requirement ч. фокуса!'
            : '$requirement hours of total focus!';
      case AchievementType.dailyPomodoros:
        return l10n.lang == AppLanguage.ru
            ? '$requirement помидоро за один день!'
            : '$requirement pomodoros in a single day!';
      case AchievementType.tasksCompleted:
        return l10n.lang == AppLanguage.ru
            ? 'Выполнено $requirement задач!'
            : 'Completed $requirement tasks!';
    }
  }
}

const List<Achievement> allAchievements = [
  Achievement(
    id: 'first_step',
    name: 'Birinchi qadam',
    description: 'Birinchi pomodoroni bajardingiz!',
    emoji: '🌱',
    requirement: 1,
    type: AchievementType.totalPomodoros,
  ),
  Achievement(
    id: 'getting_started',
    name: 'Boshlang\'ich',
    description: '10 ta pomodoro bajardingiz',
    emoji: '🌿',
    requirement: 10,
    type: AchievementType.totalPomodoros,
  ),
  Achievement(
    id: 'half_century',
    name: 'Yarim asr',
    description: '50 ta pomodoro bajardingiz!',
    emoji: '🎖️',
    requirement: 50,
    type: AchievementType.totalPomodoros,
  ),
  Achievement(
    id: 'on_fire',
    name: 'Olov',
    description: '3 kunlik streak!',
    emoji: '🔥',
    requirement: 3,
    type: AchievementType.streak,
  ),
  Achievement(
    id: 'flow_state',
    name: 'Oqim holati',
    description: '7 kunlik streak!',
    emoji: '🌊',
    requirement: 7,
    type: AchievementType.streak,
  ),
  Achievement(
    id: 'two_weeks',
    name: 'Ikki hafta',
    description: '14 kunlik streak!',
    emoji: '📅',
    requirement: 14,
    type: AchievementType.streak,
  ),
  Achievement(
    id: 'lightning',
    name: 'Chaqmoq',
    description: 'Bir kunda 8 ta pomodoro!',
    emoji: '⚡',
    requirement: 8,
    type: AchievementType.dailyPomodoros,
  ),
  Achievement(
    id: 'superhero',
    name: 'Super qahramon',
    description: 'Bir kunda 12 ta pomodoro!',
    emoji: '🦸',
    requirement: 12,
    type: AchievementType.dailyPomodoros,
  ),
  Achievement(
    id: 'sharp_shooter',
    name: 'Aniq nishon',
    description: '10 ta vazifani bajardingiz',
    emoji: '🎯',
    requirement: 10,
    type: AchievementType.tasksCompleted,
  ),
  Achievement(
    id: 'task_master',
    name: 'Vazifa ustasi',
    description: '50 ta vazifani bajardingiz!',
    emoji: '📝',
    requirement: 50,
    type: AchievementType.tasksCompleted,
  ),
  Achievement(
    id: 'centurion',
    name: 'Yuz pomodoro',
    description: 'Jami 100 ta pomodoro!',
    emoji: '💯',
    requirement: 100,
    type: AchievementType.totalPomodoros,
  ),
  Achievement(
    id: 'ten_hours',
    name: '10 soat fokus',
    description: 'Jami 10 soat fokus vaqti!',
    emoji: '⏰',
    requirement: 10,
    type: AchievementType.totalHours,
  ),
  Achievement(
    id: 'fifty_hours',
    name: '50 soat fokus',
    description: 'Jami 50 soat fokus!',
    emoji: '🕐',
    requirement: 50,
    type: AchievementType.totalHours,
  ),
  Achievement(
    id: 'diamond',
    name: 'Olmos',
    description: '30 kunlik streak!',
    emoji: '💎',
    requirement: 30,
    type: AchievementType.streak,
  ),
  Achievement(
    id: 'mountain',
    name: "Cho'qqi",
    description: 'Jami 100 soat fokus!',
    emoji: '🏔️',
    requirement: 100,
    type: AchievementType.totalHours,
  ),
  Achievement(
    id: 'star',
    name: 'Yulduz',
    description: '500 ta pomodoro bajardingiz!',
    emoji: '🌟',
    requirement: 500,
    type: AchievementType.totalPomodoros,
  ),
  Achievement(
    id: 'king',
    name: 'Shoh',
    description: '100 kunlik streak!',
    emoji: '👑',
    requirement: 100,
    type: AchievementType.streak,
  ),
  Achievement(
    id: 'legend',
    name: 'Legenda',
    description: '1000 ta pomodoro!',
    emoji: '🏆',
    requirement: 1000,
    type: AchievementType.totalPomodoros,
  ),
];

// ═══════════════════════════════════════════════════════════════════════════════
// FOYDALANUVCHI DARAJALARI (USER LEVELS)
// ═══════════════════════════════════════════════════════════════════════════════

class UserLevel {
  final int level;
  final String name;
  final String emoji;
  final int minPomodoros;

  const UserLevel({
    required this.level,
    required this.name,
    required this.emoji,
    required this.minPomodoros,
  });

  String getName(AppLocalizations l10n) {
    if (level >= 1 && level <= 10) {
      return l10n.levelNames[level - 1];
    }
    return name;
  }
}

const List<UserLevel> userLevels = [
  UserLevel(level: 1, name: 'Yangi boshlovchi', emoji: '🌱', minPomodoros: 0),
  UserLevel(level: 2, name: "O'quvchi", emoji: '📗', minPomodoros: 11),
  UserLevel(level: 3, name: 'Ishchan', emoji: '⚡', minPomodoros: 51),
  UserLevel(level: 4, name: 'Professional', emoji: '🎯', minPomodoros: 151),
  UserLevel(level: 5, name: 'Mutaxassis', emoji: '💎', minPomodoros: 301),
  UserLevel(level: 6, name: 'Master', emoji: '🔥', minPomodoros: 501),
  UserLevel(level: 7, name: 'Grandmaster', emoji: '👑', minPomodoros: 751),
  UserLevel(level: 8, name: 'Legenda', emoji: '🏆', minPomodoros: 1001),
  UserLevel(level: 9, name: 'Afsonaviy', emoji: '⭐', minPomodoros: 2001),
  UserLevel(level: 10, name: 'Immortal', emoji: '🌟', minPomodoros: 5001),
];

UserLevel getLevelForPomodoros(int totalPomodoros) {
  UserLevel current = userLevels.first;
  for (final level in userLevels) {
    if (totalPomodoros >= level.minPomodoros) {
      current = level;
    } else {
      break;
    }
  }
  return current;
}

UserLevel? getNextLevel(int totalPomodoros) {
  for (final level in userLevels) {
    if (totalPomodoros < level.minPomodoros) {
      return level;
    }
  }
  return null;
}

double getLevelProgress(int totalPomodoros) {
  final current = getLevelForPomodoros(totalPomodoros);
  final next = getNextLevel(totalPomodoros);
  if (next == null) return 1.0;
  final range = next.minPomodoros - current.minPomodoros;
  final progress = totalPomodoros - current.minPomodoros;
  return (progress / range).clamp(0.0, 1.0);
}


// ═══════════════════════════════════════════════════════════════════════════════
// POMODORO TEXNIKASI HAQIDA
// ═══════════════════════════════════════════════════════════════════════════════

const String pomodoroHistory = '''
🍅 Pomodoro Texnikasi

Francesco Cirillo tomonidan 1980-yillarning oxirida yaratilgan. 
Italyan tilida "pomodoro" — "pomidor" degan ma'noni anglatadi, 
chunki Cirillo pomidor shaklidagi oshxona taymeridan foydalangan.

📌 Asosiy qoidalar:
1. Vazifani tanlang
2. 25 daqiqa to'liq diqqat bilan ishlang
3. 5 daqiqa qisqa tanaffus oling
4. 4 ta seansdan keyin 15-30 daqiqa uzoq tanaffus oling

🌍 Dunyo bo'ylab millionlab talabalar, dasturchilar, yozuvchilar, 
va professionallar bu texnikadan foydalanadi.

📊 Tadqiqotlar shuni ko'rsatadiki, Pomodoro texnikasi:
• Diqqatni 40% oshiradi
• Prokrastinatsiyani 50% kamaytiradi  
• Ish samaradorligini 25% yaxshilaydi
• Stressni sezilarli darajada kamaytiradi
''';

// ═══════════════════════════════════════════════════════════════════════════════
// DEFAULT VAQTLAR
// ═══════════════════════════════════════════════════════════════════════════════

class DefaultDurations {
  DefaultDurations._();
  static const int focusMinutes = 25;
  static const int shortBreakMinutes = 5;
  static const int longBreakMinutes = 15;
  static const int sessionsBeforeLongBreak = 4;
  static const int dailyGoal = 8;
}

// ═══════════════════════════════════════════════════════════════════════════════
// TEMA AKSENT RANGLARI (APP THEME ACCENTS)
// ═══════════════════════════════════════════════════════════════════════════════

enum AppThemeAccent { red, blue, green, purple, orange, teal }

extension AppThemeAccentExt on AppThemeAccent {
  Color get primary {
    switch (this) {
      case AppThemeAccent.red:
        return AppColors.primary;
      case AppThemeAccent.blue:
        return const Color(0xFF2563EB);
      case AppThemeAccent.green:
        return const Color(0xFF10B981);
      case AppThemeAccent.purple:
        return const Color(0xFF8B5CF6);
      case AppThemeAccent.orange:
        return const Color(0xFFF59E0B);
      case AppThemeAccent.teal:
        return const Color(0xFF06B6D4);
    }
  }

  Color get startColor {
    switch (this) {
      case AppThemeAccent.red:
        return AppColors.focusStart;
      case AppThemeAccent.blue:
        return const Color(0xFF00C6FF);
      case AppThemeAccent.green:
        return const Color(0xFF11998E);
      case AppThemeAccent.purple:
        return const Color(0xFF7C3AED);
      case AppThemeAccent.orange:
        return const Color(0xFFFF8008);
      case AppThemeAccent.teal:
        return const Color(0xFF06B6D4);
    }
  }

  Color get endColor {
    switch (this) {
      case AppThemeAccent.red:
        return AppColors.focusEnd;
      case AppThemeAccent.blue:
        return const Color(0xFF0072FF);
      case AppThemeAccent.green:
        return const Color(0xFF38EF7D);
      case AppThemeAccent.purple:
        return const Color(0xFFC084FC);
      case AppThemeAccent.orange:
        return const Color(0xFFFFC837);
      case AppThemeAccent.teal:
        return const Color(0xFF3B82F6);
    }
  }

  LinearGradient get gradient => LinearGradient(
        colors: [startColor, endColor],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  String get emoji {
    switch (this) {
      case AppThemeAccent.red:
        return '🍅';
      case AppThemeAccent.blue:
        return '🌊';
      case AppThemeAccent.green:
        return '🌿';
      case AppThemeAccent.purple:
        return '🍇';
      case AppThemeAccent.orange:
        return '🔥';
      case AppThemeAccent.teal:
        return '💎';
    }
  }

  String getLabel(AppLocalizations l10n) {
    switch (this) {
      case AppThemeAccent.red:
        return l10n.accentRed;
      case AppThemeAccent.blue:
        return l10n.accentBlue;
      case AppThemeAccent.green:
        return l10n.accentGreen;
      case AppThemeAccent.purple:
        return l10n.accentPurple;
      case AppThemeAccent.orange:
        return l10n.accentOrange;
      case AppThemeAccent.teal:
        return l10n.accentTeal;
    }
  }
}
