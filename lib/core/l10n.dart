import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// TIL KODI (LANGUAGE CODE)
// ═══════════════════════════════════════════════════════════════════════════════

enum AppLanguage { uz, ru, en }

extension AppLanguageExt on AppLanguage {
  String get code {
    switch (this) {
      case AppLanguage.uz: return 'uz';
      case AppLanguage.ru: return 'ru';
      case AppLanguage.en: return 'en';
    }
  }

  String get nativeName {
    switch (this) {
      case AppLanguage.uz: return "O'zbekcha";
      case AppLanguage.ru: return 'Русский';
      case AppLanguage.en: return 'English';
    }
  }

  String get flag {
    switch (this) {
      case AppLanguage.uz: return '🇺🇿';
      case AppLanguage.ru: return '🇷🇺';
      case AppLanguage.en: return '🇬🇧';
    }
  }

  int get storageIndex {
    switch (this) {
      case AppLanguage.uz: return 0;
      case AppLanguage.ru: return 1;
      case AppLanguage.en: return 2;
    }
  }

  static AppLanguage fromIndex(int i) {
    switch (i) {
      case 1: return AppLanguage.ru;
      case 2: return AppLanguage.en;
      default: return AppLanguage.uz;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// TARJIMALAR (TRANSLATIONS)
// ═══════════════════════════════════════════════════════════════════════════════

class AppLocalizations {
  final AppLanguage lang;
  const AppLocalizations(this.lang);

  // ── APP GENERAL ──
  String get appTitle => _t('Pomodoro', 'Pomodoro', 'Pomodoro');

  // ── BOTTOM NAV ──
  String get navTimer => _t('Timer', 'Таймер', 'Timer');
  String get navTasks => _t('Vazifalar', 'Задачи', 'Tasks');
  String get navDaily => _t('Kundalik', 'Журнал', 'Daily');
  String get navBreathe => _t('Nafas', 'Отдых', 'Breathe');
  String get navStats => _t('Statistika', 'Статистика', 'Stats');
  String get navGarden => _t('Bog\'', 'Сад', 'Garden');
  String get navSettings => _t('Sozlamalar', 'Настройки', 'Settings');
  String get navStreak => _t('Streak', 'Серия', 'Streak');
  String get navAchievements => _t('Nishon', 'Значки', 'Awards');
  String get navMusic => _t('Musiqa', 'Музыка', 'Music');

  // ── TIMER SCREEN ──
  String get timerModeFocus => _t('DIQQAT', 'ФОКУС', 'FOCUS');
  String get timerModeShortBreak => _t('QISQA DAM', 'КОР. ПЕРЕРЫВ', 'SHORT BREAK');
  String get timerModeLongBreak => _t('UZOQ DAM', 'ДЛ. ПЕРЕРЫВ', 'LONG BREAK');
  String get timerTodayGoal => _t('Bugungi asosiy maqsad', 'Цель на сегодня', "Today's main goal");
  String get timerNoGoal => _t("Maqsad belgilanmagan. O'rnatish uchun bosing!", 'Цель не задана. Нажмите!', 'No goal set. Tap to add!');
  String get timerGoalTitle => _t('Bugungi maqsad', 'Цель на сегодня', "Today's Goal");
  String get timerGoalHint => _t('Bugun nima qilmoqchisiz?', 'Что планируете сегодня?', 'What do you plan today?');
  String get timerSave => _t('Saqlash', 'Сохранить', 'Save');
  String get timerCancel => _t('Bekor qilish', 'Отмена', 'Cancel');
  String get timerSessions => _t('seans', 'сеанс', 'sessions');
  String get timerCompletedFocusTitle => _t('Barakalla! 🎉', 'Отлично! 🎉', 'Well done! 🎉');
  String get timerCompletedBreakTitle => _t('Dam olish tugadi!', 'Отдых завершён!', 'Break is over!');
  String get timerCompletedFocusBody => _t('Diqqat vaqti tugadi.\nEndi biroz dam oling!', 'Время фокуса истекло.\nПора немного отдохнуть!', 'Focus time is up.\nTake a short break!');
  String get timerCompletedBreakBody => _t('Yana ishlashga tayyormisiz?', 'Готовы вернуться к работе?', 'Ready to get back to work?');
  String get timerWaitBtn => _t('Kutib turaman', 'Подожду', 'Wait');
  String get timerBreakBtn => _t('Dam olish', 'Отдыхать', 'Take break');
  String get timerStartBtn => _t('Boshlash!', 'Начать!', 'Start!');
  String get timerNewAchievement => _t('Yangi yutuq! 🎉', 'Новое достижение! 🎉', 'New Achievement! 🎉');
  String get timerTodayProgress => _t('Bugungi natija', 'Результат дня', "Today's result");
  String get timerAmbientSound => _t('Fon ovozi', 'Фоновый звук', 'Ambient sound');

  // ── TASKS SCREEN ──
  String get tasksTitle => _t('Vazifalar', 'Задачи', 'Tasks');
  String get tasksSubtitle => _t("Bugungi vazifalarni bajaramiz 📝", 'Выполняем задачи дня 📝', "Let's complete today's tasks 📝");
  String get tasksAdd => _t("Vazifa qo'shish", 'Добавить задачу', 'Add Task');
  String get tasksName => _t('Vazifa nomi', 'Название задачи', 'Task Name');
  String get tasksNameHint => _t('Masalan: Matematika uyga vazifasi', 'Например: Домашнее задание', 'E.g.: Math homework');
  String get tasksCategory => _t('Kategoriya', 'Категория', 'Category');
  String get tasksEstimate => _t('Rejalashtirilgan pomodoro', 'Планируемые помидоро', 'Estimated pomodoros');
  String get tasksEmpty => _t("Hozircha vazifalar yo'q.\nQo'shish uchun + ni bosing!", "Задач пока нет.\nНажмите + для добавления!", "No tasks yet.\nTap + to add one!");
  String get tasksFilterAll => _t('Barchasi', 'Все', 'All');
  String get tasksFilterActive => _t('Faol', 'Активные', 'Active');
  String get tasksFilterDone => _t('Bajarilgan', 'Выполненные', 'Completed');
  String get tasksStart => _t('Boshlash', 'Начать', 'Start');
  String get tasksDelete => _t("O'chirish", 'Удалить', 'Delete');
  String get tasksEdit => _t('Tahrirlash', 'Редактировать', 'Edit');
  String get taskPriorityHigh => _t('🔥 Yuqori', '🔥 Высокий', '🔥 High');
  String get taskPriorityMedium => _t('⚡ O\'rta', '⚡ Средний', '⚡ Medium');
  String get taskPriorityLow => _t('🌱 Past', '🌱 Низкий', '🌱 Low');

  // Task categories
  String get catStudy => _t("O'qish", 'Учёба', 'Study');
  String get catCoding => _t('Dasturlash', 'Программирование', 'Coding');
  String get catWriting => _t('Yozish', 'Письмо', 'Writing');
  String get catCreative => _t('Ijod', 'Творчество', 'Creative');
  String get catHomework => _t('Uy ishi', 'Дом. задание', 'Homework');
  String get catOther => _t('Boshqa', 'Другое', 'Other');
  String get catWork => _t('Ish', 'Работа', 'Work');
  String get catSport => _t('Sport', 'Спорт', 'Sport');
  String get tasksSortPriority => _t('Muhimlar tepada', 'Важные сверху', 'Priority first');

  // ── DAILY SCREEN ──
  String get dailyTitle => _t('Kundalik', 'Журнал', 'Daily');
  String get dailySubtitle => _t("Har kuni o'zingizni rivojlantiring 📅", 'Развивайтесь каждый день 📅', 'Grow every day 📅');
  String get dailyToday => _t('Bugun', 'Сегодня', 'Today');
  String get dailyYesterday => _t('Kecha', 'Вчера', 'Yesterday');
  String get dailyHabitsTab => _t('Odatlar', 'Привычки', 'Habits');
  String get dailyNotesTab => _t('Eslatmalar', 'Заметки', 'Notes');
  String get dailyPomodorosTab => _t('Pomodoro', 'Помидоро', 'Pomodoros');
  String get dailyAddHabit => _t("Odat qo'shish", 'Добавить привычку', 'Add Habit');
  String get dailyAddNote => _t("Eslatma qo'shish", 'Добавить заметку', 'Add Note');
  String get dailyMood => _t('Kayfiyat', 'Настроение', 'Mood');
  String get dailyFocusTime => _t('Fokus vaqti', 'Время фокуса', 'Focus Time');
  String get dailyMinutes => _t('daq', 'мин', 'min');
  String get dailyHabitsEmpty => _t("Hali odatlar yo'q. Odat qo'shing!", 'Привычек пока нет. Добавьте!', 'No habits yet. Add one!');
  String get dailyNotesEmpty => _t("Hali eslatmalar yo'q.", 'Заметок пока нет.', 'No notes yet.');
  String get dailyNoteHint => _t("Bugungi fikrlaringiz...", 'Ваши мысли сегодня...', 'Your thoughts today...');
  String get dailySummary => _t('Kundalik xulosalar', 'Дневные итоги', 'Daily summaries');
  String get dailyCurrentThoughts => _t('Hozirgi fikrlaringiz...', 'Ваши текущие мысли...', 'Your current thoughts...');
  String dailyStreak(int days) => _t('🔥 $days kunlik streak', '🔥 Серия: $days дней', '🔥 $days day streak');
  String get dailyBrainTrainingTab => _t('Mashq', 'Игры', 'Mind');
  String get dailyHistoryTab => _t('Tarix', 'История', 'History');

  // AI Coach messages
  String aiCoachStreak(int streak) => _t(
    'Siz $streak kundan beri faolsiz! 🔥 Bugun ham streakni davom ettiramizmi?',
    'Вы активны уже $streak дней! 🔥 Продолжим серию сегодня?',
    'You have been active for $streak days! 🔥 Keep the streak going today?',
  );
  String aiCoachGreatWork(int count) => _t(
    'Bugun zo\'r ishladingiz! ($count ta pomodoro) ☕ Miyaga dam berish esdan chiqmasin.',
    'Отличная работа сегодня! ($count помидоро) ☕ Не забудьте дать мозгу отдохнуть.',
    'Great work today! ($count pomodoros) ☕ Remember to take a break.',
  );
  String get aiCoachMorningStart => _t(
    'Xayrli tong! 🌅 Eng qiyin vazifani hoziroq birinchi pomodoro bilan boshlang.',
    'Доброе утро! 🌅 Начните самую важную задачу с первого помидоро прямо сейчас.',
    'Good morning! 🌅 Tackle your most important task with the first pomodoro.',
  );
  String aiCoachMorningProductive(int count) => _t(
    'Tong barakali o\'tyapti! Hozirgacha $count ta pomodoro tugatdingiz. 🚀',
    'Продуктивное утро! Вы уже завершили $count помидоро. 🚀',
    'Productive morning! You have already finished $count pomodoros. 🚀',
  );
  String get aiCoachEveningZero => _t(
    'Bugun diqqatni jamlashga vaqt bo\'lmadimi? Hechqisi yo\'q, ertaga yangi kun! 🌙',
    'Не успели сфокусироваться сегодня? Ничего страшного, завтра новый день! 🌙',
    'No time to focus today? No worries, tomorrow is a new day! 🌙',
  );
  String get aiCoachEveningDone => _t(
    'Kechki payt! Bugungi mehnatingiz uchun tashakkur, endi biroz dam oling. 😴',
    'Добрый вечер! Спасибо за работу сегодня, теперь немного отдохните. 😴',
    'Good evening! Thank you for your hard work today, now get some rest. 😴',
  );
  String get aiCoachTimePassing => _t(
    'Vaqt o\'tyapti! ⏱️ Hozir 25 daqiqalik fokus bilan boshlash uchun ayni muddao.',
    'Время идёт! ⏱️ Самое время начать с 25-минутного фокуса.',
    'Time is ticking! ⏱️ Great moment to start with a 25-minute focus session.',
  );
  String get aiCoachKeepGoing => _t(
    'Yaxshi ketyapsiz! Yana bitta pomodoro bilan natijani mustahkamlaymizmi? 💪',
    'Отличный темп! Закрепим результат ещё одним помидоро? 💪',
    'Great momentum! Reinforce your progress with one more pomodoro? 💪',
  );
  String get dailyDayNames {
    switch (lang) {
      case AppLanguage.uz: return 'Du Se Ch Pa Ju Sh Ya';
      case AppLanguage.ru: return 'Пн Вт Ср Чт Пт Сб Вс';
      case AppLanguage.en: return 'Mo Tu We Th Fr Sa Su';
    }
  }
  List<String> get shortDayNames {
    switch (lang) {
      case AppLanguage.uz: return ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];
      case AppLanguage.ru: return ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
      case AppLanguage.en: return ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    }
  }

  // ── STATS SCREEN ──
  String get statsTitle => _t('Statistika', 'Статистика', 'Statistics');
  String get statsSubtitle => _t('Rivojlanishingizni kuzating 📈', 'Отслеживайте прогресс 📈', 'Track your progress 📈');
  String get statsTotal => _t('Jami', 'Всего', 'Total');
  String get statsStreak => _t('Streak', 'Серия', 'Streak');
  String get statsDays => _t('kun', 'дней', 'days');
  String get statsHours => _t('soat', 'часов', 'hours');
  String get statsPomodoros => _t('pomodoro', 'помидоро', 'pomodoros');
  String get statsWeekly => _t('Haftalik', 'Еженедельно', 'Weekly');
  String get statsMonthly => _t('Oylik', 'Ежемесячно', 'Monthly');
  String get statsAchievements => _t('Yutuqlar', 'Достижения', 'Achievements');
  String get statsLevel => _t('Daraja', 'Уровень', 'Level');
  String get statsNoData => _t("Ma'lumot yo'q", 'Нет данных', 'No data');
  String get statsTodayPomodoros => _t('Bugungi', 'Сегодня', 'Today');
  String get statsWeekPomodoros => _t('Haftalik', 'За неделю', 'This week');
  String get statsTotalHours => _t('Jami soat', 'Всего часов', 'Total hours');
  String get statsBestDay => _t('Eng yaxshi kun', 'Лучший день', 'Best day');
  String get statsPersonalRecords => _t('Shaxsiy rekordlar', 'Личные рекорды', 'Personal Records');
  String get statsMostPomodorosDay => _t("Bir kunda eng ko'p", 'Больше всего за день', 'Most in a day');
  String get statsLongestStreak => _t('Eng uzun streak', 'Самая длинная серия', 'Longest streak');
  String get statsTotalTasks => _t('Jami vazifalar', 'Всего задач', 'Total tasks');
  String get statsTotalFocus => _t('Jami fokus vaqti', 'Общее время фокуса', 'Total focus time');
  String get statsLast30Days => _t("So'nggi 30 kun", 'Последние 30 дней', 'Last 30 days');
  String get statsAIAssessment => _t('Haftalik Tahlil', 'Еженедельный анализ', 'Weekly Analysis');
  String get statsLess => _t('Kam', 'Мало', 'Less');
  String get statsMore => _t("Ko'p", 'Много', 'More');
  String get statsAIInsightGreat => _t("Siz bu hafta juda faol bo'ldingiz! O'tgan haftaga qaraganda ancha ko'p ishlamoqdasiz. Dam olishni ham unutmang!", "Вы были очень активны на этой неделе! Работаете намного больше, чем на прошлой. Не забывайте отдыхать!", "You've been very active this week! Working much more than last week. Don't forget to rest!");
  String get statsAIInsightGood => _t("Yaxshi tempdasiz! Har kuni kamida 2 ta pomodoro qilishga harakat qiling, shunda natijalar barqaror bo'ladi.", "В хорошем темпе! Старайтесь делать как минимум 2 помидоро каждый день для стабильных результатов.", "Great pace! Try to do at least 2 pomodoros every day for consistent results.");
  String get statsAIInsightStart => _t("Pomodoro usulini bugundan boshlang! Kuniga atigi 1 ta pomodoro (25 daqiqa) katta ishlarning boshlanishi bo'lishi mumkin.", "Начните использовать метод Помидоро сегодня! Всего 1 помидоро (25 минут) в день может стать началом больших дел.", "Start the Pomodoro method today! Just 1 pomodoro (25 minutes) a day can be the start of great things.");
  String get statsAIInsightPotential => _t("Sizda potentsial bor! Eng qiyin narsa - bu boshlash. Hozir bitta kichik vazifani tanlang va 25 daqiqa faqat shunga e'tibor qarating.", "У вас есть потенциал! Самое сложное - это начать. Выберите одну маленькую задачу сейчас и сфокусируйтесь на ней 25 минут.", "You have potential! The hardest part is starting. Pick one small task now and focus on it for 25 minutes.");
  String get statsAnnualActivity => _t('🗓️ Yillik Faollik', '🗓️ Годовая активность', '🗓️ Annual Activity');

  // ── BREATHE SCREEN ──
  String get breatheTitle => _t('Nafas mashqlari', 'Дыхательные упражнения', 'Breathing Exercises');
  String get breatheSubtitle => _t('Stressni kamaytiring 🌬️', 'Снизьте стресс 🌬️', 'Reduce stress 🌬️');
  String get breatheInhale => _t('Nafas oling', 'Вдох', 'Inhale');
  String get breatheHold => _t('Ushlab turing', 'Задержите', 'Hold');
  String get breatheExhale => _t('Nafas chiqaring', 'Выдох', 'Exhale');
  String get breatheStart => _t('Boshlash', 'Начать', 'Start');
  String get breatheStop => _t("To'xtatish", 'Остановить', 'Stop');
  String get breatheCycles => _t('ta sikl', 'циклов', 'cycles');
  String get breatheTech478 => _t('4-7-8 texnikasi', 'Техника 4-7-8', '4-7-8 Technique');
  String get breatheBoxTech => _t('Quti nafasi', 'Квадратное дыхание', 'Box Breathing');
  String get breatheRelax => _t('Tinchlantiruvchi', 'Расслабляющее', 'Calming');
  String get breatheReady => _t('Tayyor', 'Готовы', 'Ready');
  String get breatheCompleted => _t('ta sikl bajarildi', 'циклов выполнено', 'cycles completed');

  // ── BRAIN GAMES ──
  String get gameLockedTitle => _t('O\'yinlar qulflangan!', 'Игры заблокированы!', 'Games locked!');
  String get gameLockedDesc => _t(
    'Fokus vaqtida chalg\'imang.\nTanaffus vaqtida qaytib keling.',
    'Не отвлекайтесь во время фокуса.\nВозвращайтесь во время перерыва.',
    'Stay focused.\nCome back during break time.',
  );
  String get gameMemoryTab => _t('🃏 Xotira', '🃏 Память', '🃏 Memory');
  String get gameMathTab => _t('🔢 Matematik', '🔢 Математика', '🔢 Math');

  // ── VIRTUAL GARDEN ──
  String get gardenTitle => _t('Virtual Bog\'', 'Виртуальный сад', 'Virtual Garden');
  String get gardenWhatIsThis => _t('Bu nima?', 'Что это такое?', 'What is this?');
  String get gardenDesc => _t(
    'Diqqatni jamlagan har bir daqiqangiz uchun 1 tanga olasiz. Tangalarga o\'simliklar olib, o\'z virtual bog\'ingizni yarating!',
    'За каждую минуту концентрации вы получаете 1 монету. Покупайте растения за монеты и создайте свой виртуальный сад!',
    'You earn 1 coin for every minute of focus. Buy plants with coins and grow your virtual garden!',
  );
  String get gardenSelected => _t('Tanlangan', 'Выбрано', 'Selected');
  String get gardenOwned => _t('Mavjud', 'Куплено', 'Owned');
  String get gardenBuy => _t('Sotib olish', 'Купить', 'Buy');
  String gardenBuyConfirm(String name, int price) => _t(
    '$name ni $price tangaga sotib olasizmi?',
    'Купить $name за $price монет?',
    'Buy $name for $price coins?',
  );
  String get gardenNotEnoughCoins => _t('Tangalar yetarli emas', 'Недостаточно монет', 'Not enough coins');
  String gardenNotEnoughCoinsDesc(int price, int streak) => _t(
    'Bu o\'simlikni ochish uchun sizga $price tanga va $streak kunlik streak kerak.',
    'Для открытия этого растения нужно $price монет и серия из $streak дней.',
    'To unlock this plant you need $price coins and a $streak-day streak.',
  );
  String get gardenLevelLocked => _t('Daraja yetarli emas', 'Недостаточный уровень', 'Level too low');
  String gardenLevelLockedDesc(int level) => _t(
    'Bu o\'simlikni ochish uchun sizga kamida Lv. $level darajasi kerak.\nKo\'proq fokus vaqtini to\'plab darajangizni oshiring!',
    'Для этого растения требуется минимум Lv. $level.\nНабирайте больше времени фокуса для повышения уровня!',
    'You need at least Lv. $level to unlock this plant.\nFocus more to level up!',
  );

  // Plant names
  String get plantSeed => _t('Urug\'', 'Семечко', 'Seed');
  String get plantSprout => _t('Nihol', 'Росток', 'Sprout');
  String get plantDaisy => _t('Moychechak', 'Ромашка', 'Daisy');
  String get plantCactus => _t('Kaktus', 'Кактус', 'Cactus');
  String get plantRose => _t('Atirgul', 'Роза', 'Rose');
  String get plantPine => _t('Qarag\'ay', 'Сосна', 'Pine');
  String get plantOak => _t('Eman', 'Дуб', 'Oak');
  String get plantGoldenTree => _t('Oltin daraxt', 'Золотое дерево', 'Golden Tree');

  // ── SETTINGS SCREEN ──
  String get settingsTitle => _t('Sozlamalar', 'Настройки', 'Settings');
  String get settingsSubtitle => _t("Ilovani o'zingizga moslang ⚙️", 'Настройте приложение ⚙️', 'Customize the app ⚙️');
  String get settingsTimerSection => _t('⏱️ Timer sozlamalari', '⏱️ Настройки таймера', '⏱️ Timer Settings');
  String get settingsDailyGoalSection => _t('🎯 Kunlik maqsad', '🎯 Дневная цель', '🎯 Daily Goal');
  String get settingsFocusLabel => _t('🎯 Diqqat vaqti', '🎯 Время фокуса', '🎯 Focus time');
  String get settingsShortBreakLabel => _t('☕ Qisqa tanaffus', '☕ Короткий перерыв', '☕ Short break');
  String get settingsLongBreakLabel => _t('🌿 Uzoq tanaffus', '🌿 Длинный перерыв', '🌿 Long break');
  String get settingsSessionsLabel => _t('🔄 Seanslar soni', '🔄 Кол-во сеансов', '🔄 Sessions count');
  String get settingsDailyGoalLabel => _t('Kunlik pomodoro maqsadi', 'Дневная цель помидоро', 'Daily pomodoro goal');
  String get settingsMinutes => _t('daqiqa', 'мин', 'min');
  String get settingsPcs => _t('ta', 'шт', 'pcs');
  String get settingsAutostartSection => _t('🔁 Avtomatik boshlash', '🔁 Автозапуск', '🔁 Auto-start');
  String get settingsAutostartBreak => _t('Tanaffusni avtomatik boshlash', 'Авто-запуск перерыва', 'Auto-start break');
  String get settingsAutostartFocus => _t('Diqqat vaqtini avtomatik boshlash', 'Авто-запуск фокуса', 'Auto-start focus');
  String get settingsStrictMode => _t('Fokus Rejimi (Strict Mode)', 'Строгий режим', 'Strict Mode');
  String get settingsStrictModeDesc => _t("Ilovadan chiqsangiz vazifa bekor qilinadi", 'При выходе задача будет отменена', 'Task will be canceled if you leave');
  String get settingsNotifTab => _t('Bildirishnoma', 'Уведомления', 'Alerts');
  String get settingsGeneralTab => _t('Umumiy', 'Общие', 'General');
  String get settingsNotifSection => _t('🔔 Bildirishnomalar', '🔔 Уведомления', '🔔 Notifications');
  String get settingsNotifEnabled => _t('Bildirishnomalarni yoqish', 'Включить уведомления', 'Enable notifications');
  String get settingsSound => _t('Ovoz', 'Звук', 'Sound');
  String get settingsSoundType => _t('Ovoz turi', 'Тип звука', 'Sound type');
  
  // Timer Sounds
  String get soundBell => _t("Qo'ng'iroq", 'Колокольчик', 'Bell');
  String get soundChime => _t('Jarang', 'Перезвон', 'Chime');
  String get soundDigital => _t('Raqamli', 'Цифровой', 'Digital');
  String get soundSoft => _t('Yumshoq', 'Мягкий', 'Soft');

  // Ambient Sounds
  String get ambientNone => _t("Yo'q", 'Нет', 'None');
  String get ambientLofi => _t('Lo-Fi Musiqa', 'Lo-Fi Музыка', 'Lo-Fi Beats');
  String get ambientRain => _t("Yomg'ir", 'Дождь', 'Rain');
  String get ambientForest => _t("O'rmon", 'Лес', 'Forest');
  String get ambientCafe => _t('Kafe', 'Кафе', 'Cafe');
  String get ambientWhiteNoise => _t('Oq shovqin', 'Белый шум', 'White Noise');

  String get settingsMinutesShort => _t('daq', 'мин', 'min');
  String get settingsHoursShort => _t('soat', 'ч', 'hr');
  String get settingsVibration => _t('Vibratsiya', 'Вибрация', 'Vibration');
  String get settingsReminderEnabled => _t('Davriy eslatmalar', 'Периодические напоминания', 'Periodic reminders');
  String get settingsReminderInterval => _t("Eslatma oralig'i", 'Интервал напоминаний', 'Reminder interval');
  String get settingsAppearanceSection => _t("🎨 Ko'rinish", '🎨 Внешний вид', '🎨 Appearance');
  String get settingsTheme => _t('Tema', 'Тема', 'Theme');
  String get settingsThemeDark => _t("Qorong'u", 'Тёмная', 'Dark');
  String get settingsThemeLight => _t("Yorug'", 'Светлая', 'Light');
  String get settingsThemeSystem => _t('Tizim', 'Системная', 'System');
  String get settingsLanguageSection => _t('🌐 Til', '🌐 Язык', '🌐 Language');
  String get settingsLanguageLabel => _t('Interfeys tili', 'Язык интерфейса', 'Interface language');
  String get settingsProfileSection => _t('👤 Profil', '👤 Профиль', '👤 Profile');
  String get settingsProfileName => _t('Ism', 'Имя', 'Name');
  String get settingsProfilePhoto => _t('Profil rasmi', 'Фото профиля', 'Profile photo');
  String get settingsProfilePhotoChange => _t("Rasmni o'zgartirish", 'Изменить фото', 'Change photo');
  String get settingsProfilePhotoRemove => _t("Rasmni o'chirish", 'Удалить фото', 'Remove photo');
  String get settingsResetSection => _t("⚠️ Ma'lumotlarni tozalash", '⚠️ Очистить данные', '⚠️ Clear data');
  String get settingsResetConfirm => _t("Barcha ma'lumotlar o'chadi. Davom etasizmi?", 'Все данные будут удалены. Продолжить?', 'All data will be deleted. Continue?');
  String get settingsResetBtn => _t("Barcha ma'lumotlarni o'chirish", 'Удалить все данные', 'Delete all data');
  String get settingsResetDone => _t("Ma'lumotlar tozalandi ✅", 'Данные очищены ✅', 'Data cleared ✅');
  String get settingsDangerZone => _t('⚠️ Xavfli zona', '⚠️ Опасная зона', '⚠️ Danger Zone');
  String get settingsDeleteAccount => _t('Akkauntni o\'chirish', 'Удалить аккаунт', 'Delete account');
  String get settingsDeleteAccountDesc => _t('Akkaunt va barcha ma\'lumotlar butunlay o\'chadi', 'Аккаунт и все данные будут удалены безвозвратно', 'Account and all data will be permanently deleted');
  String get settingsDeleteAccountConfirm => _t('Ishonchingiz komilmi? Bu amalni qaytarib bo\'lmaydi. Akkaunt va barcha ma\'lumotlaringiz o\'chib ketadi.', 'Вы уверены? Это действие необратимо. Аккаунт и все данные будут удалены.', 'Are you sure? This action is irreversible. Your account and all data will be deleted.');
  String get settingsAboutSection => _t('ℹ️ Ilova haqida', 'ℹ️ О приложении', 'ℹ️ About');
  String get settingsVersion => _t('Versiya', 'Версия', 'Version');
  String get settingsFooter => _t("O'zbek talabalari uchun 💜", "Для узбекских студентов 💜", "For Uzbek students 💜");

  // Reminder interval labels
  String reminderIntervalLabel(int minutes) {
    if (minutes < 60) return _t('$minutes daqiqada bir', 'Каждые $minutes мин', 'Every $minutes min');
    final h = minutes ~/ 60;
    return _t('$h soatda bir', 'Каждые $h ч', 'Every $h hr');
  }

  // Default habits translation
  String translateHabit(String name) {
    if (name == 'Ertalab mashq') return _t('Ertalab mashq', 'Утренняя зарядка', 'Morning workout');
    if (name == "Kitob o'qish") return _t("Kitob o'qish", 'Чтение книг', 'Reading books');
    if (name == 'Meditatsiya') return _t('Meditatsiya', 'Медитация', 'Meditation');
    if (name == 'Suv ichish (8 stakan)') return _t('Suv ichish (8 stakan)', 'Пить воду (8 стаканов)', 'Drink water (8 glasses)');
    if (name == "Erta uyg'onish") return _t("Erta uyg'onish", 'Раннее пробуждение', 'Wake up early');
    return name;
  }

  // ── ONBOARDING ──
  String get onboardingWelcomeTitle => _t('Xush kelibsiz!', 'Добро пожаловать!', 'Welcome!');
  String get onboardingWelcomeSubtitle => _t('Pomodoro Timer — vaqtingizni samarali boshqarish\nva diqqatingizni kuchaytirish uchun eng yaxshi usul.', 'Pomodoro Timer — лучший способ эффективно\nуправлять своим временем и концентрацией.', 'Pomodoro Timer — the best way to manage\nyour time and focus efficiently.');
  String get onboardingHowItWorks => _t('Qanday ishlaydi?', 'Как это работает?', 'How it works?');
  String get onboardingStep1Title => _t('25 daqiqa fokus', '25 минут фокуса', '25 minutes focus');
  String get onboardingStep1Desc => _t('Bitta vazifaga diqqatingizni jamlang', 'Сконцентрируйтесь на одной задаче', 'Focus on a single task');
  String get onboardingStep2Title => _t('5 daqiqa dam olish', '5 минут перерыва', '5 minutes break');
  String get onboardingStep2Desc => _t('Qisqa tanaffus oling, miyangiz dam olsin', 'Сделайте короткий перерыв, пусть мозг отдохнет', 'Take a short break, let your brain rest');
  String get onboardingStep3Title => _t('Takrorlang', 'Повторите', 'Repeat');
  String get onboardingStep3Desc => _t('4 ta seansdan keyin 15 daqiqa uzoq dam oling', 'После 4 сессий сделайте 15-минутный перерыв', 'Take a 15 min long break after 4 sessions');
  String get onboardingSetupTitle => _t('Boshlaylik!', 'Давайте начнем!', "Let's get started!");
  String get onboardingSetupGoal => _t('Kunlik maqsadingiz', 'Ваша дневная цель', 'Your daily goal');
  String get onboardingStart => _t('Boshlash! 🚀', 'Начать! 🚀', 'Get Started! 🚀');
  String get onboardingSkip => _t("O'tkazish", 'Пропустить', 'Skip');
  String get onboardingNext => _t('Keyingi', 'Далее', 'Next');

  // ── NOTIFICATION & STRICT MODE TEXTS ──
  String get notifTimerDone => _t('Tanaffus vaqti! ☕', 'Время перерыва! ☕', 'Break time! ☕');
  String get notifTimerDoneBody => _t('Fokus vaqti tugadi. Endi biroz dam oling!', 'Время фокуса истекло. Немного отдохните!', 'Focus time is up. Take a short rest!');
  String get notifBreakDone => _t('Ishga qaytamiz! 🚀', 'Возвращаемся к работе! 🚀', 'Back to focus! 🚀');
  String get notifBreakDoneBody => _t('Tanaffus tugadi. Diqqatni jamlash vaqti keldi!', 'Перерыв окончен. Пора сфокусироваться!', 'Break is over. Time to focus!');
  String get notifReminderTitle => _t('🍅 Pomidora eslatmasi', '🍅 Напоминание Pomidora', '🍅 Pomidora Reminder');
  String notifLiveFocusTitle(String time) => _t('🍅 Diqqat: $time qoldi', '🍅 Фокус: осталось $time', '🍅 Focus: $time left');
  String notifLiveBreakTitle(String time) => _t('☕ Tanaffus: $time qoldi', '☕ Перерыв: осталось $time', '☕ Break: $time left');
  String get notifLiveFocusBody => _t('🎯 Fokus davom etmoqda — diqqatni jamlang!', '🎯 Фокус продолжается — не отвлекайтесь!', '🎯 Stay focused — you got this!');
  String get notifLiveBreakBody => _t('Dam oling, tez orada ishga qaytamiz!', 'Отдохните, скоро вернёмся к работе!', 'Take a rest, back to work soon!');
  String get strictModeBrokenTitle => _t('Fokus buzildi! 🥀', 'Фокус прерван! 🥀', 'Focus broken! 🥀');
  String get strictModeBrokenBody => _t("Siz ilovadan chiqdingiz. Qat'iy rejim sababli taymer to'xtatildi.", 'Вы вышли из приложения. Таймер остановлен из-за строгого режима.', 'You left the app. Timer stopped because Strict Mode is on.');

  // ── LOGIN & ACCOUNT ──
  String get loginSubtitle => _t('Yutuqlaringizni saqlash va boshqa qurilmalar bilan sinxronlash uchun tizimga kiring', 'Войдите, чтобы сохранить достижения и синхронизировать данные между устройствами', 'Sign in to back up your progress and sync across devices');
  String get loginWithGoogle => _t('Google orqali kirish', 'Войти через Google', 'Continue with Google');
  String get loginWithApple => _t('Apple orqali kirish', 'Войти через Apple', 'Continue with Apple');
  String get loginContinueAsGuest => _t('Hozircha mehmon sifatida davom etish', 'Продолжить как гость', 'Continue as guest for now');
  String get loginCancelledOrError => _t('Kirish bekor qilindi yoki xatolik yuz berdi', 'Вход отменён или произошла ошибка', 'Sign-in cancelled or an error occurred');
  String get settingsAccountSection => _t('🔐 Hisob', '🔐 Аккаунт', '🔐 Account');
  String get settingsGuestMode => _t('Mehmon rejimi', 'Гостевой режим', 'Guest mode');
  String get settingsSignedIn => _t('Tizimga kirilgan', 'Вы вошли в аккаунт', 'Signed in');
  String get settingsGuestSub => _t('Bulutga saqlash uchun tizimga kiring', 'Войдите для сохранения в облаке', 'Sign in to back up to the cloud');
  String get settingsSignedInSub => _t('Bulutli sinxronlash faol', 'Облачная синхронизация активна', 'Cloud sync active');
  String get settingsSignIn => _t('Kirish', 'Войти', 'Sign in');
  String get settingsSignOut => _t('Chiqish', 'Выйти', 'Sign out');
  String get settingsPrivacyPolicy => _t('Maxfiylik siyosati', 'Политика конфиденциальности', 'Privacy Policy');
  String get settingsPrivacyPolicySub => _t("Ma'lumotlaringiz qanday himoyalanishi haqida", 'Как мы защищаем ваши данные', 'How your data is handled and protected');
  String get settingsReauthError => _t("Xavfsizlik uchun avval tizimdan chiqib, qaytadan kiring va urinib ko'ring.", 'В целях безопасности выйдите, войдите снова и повторите попытку.', 'For security, please sign out, sign back in, and try again.');

  // ── EXTRA TASKS, DAILY, BREATHE & GAMES ──
  String get tasksPriorityLabel => _t('Muhimligi', 'Приоритет', 'Priority');
  String get tasksDueDateOptional => _t('Muddat (ixtiyoriy)', 'Срок (необязательно)', 'Due Date (optional)');
  String get tasksSelectDueDate => _t('Muddatni tanlash', 'Выбрать срок', 'Select due date');
  String get tasksHighPriorityBadge => _t('🔥 Yuqori muhimlik', '🔥 Высокий приоритет', '🔥 High priority');
  String tasksStartedToast(String name) => _t('🍅 "$name" vazifasi bo\'yicha fokus boshlandi!', '🍅 Фокус по задаче «$name» начат!', '🍅 Focus started for "$name"!');
  String get aiCoachTitle => _t('Kunlik Maslahatchi', 'Умный советник', 'Focus Coach');
  String dailyResultsForDate(String d) => _t('$d natijalari', 'Итоги за $d', 'Results for $d');
  String get dailyChooseEmoji => _t('Emoji tanlang', 'Выберите эмодзи', 'Choose an emoji');
  String get dailyDeleteHabitTitle => _t("Odatni o'chirish", 'Удалить привычку', 'Delete habit');
  String dailyDeleteHabitConfirm(String name) => _t('"$name" odatini o\'chirmoqchimisiz?', 'Удалить привычку «$name»?', 'Delete habit "$name"?');
  String get dailyDeleteNoteTitle => _t("Yozuvni o'chirish", 'Удалить запись', 'Delete entry');
  String get dailyDeleteNoteConfirm => _t("Bu yozuvni o'chirmoqchimisiz?", 'Удалить эту запись?', 'Delete this journal entry?');
  String get statsCopied => _t('Statistika nusxalandi! 📋', 'Статистика скопирована! 📋', 'Statistics copied! 📋');
  String get breatheBasic => _t('Oddiy', 'Базовый', 'Basic');
  String get breatheCycleSingular => _t('sikl', 'цикл', 'cycle');
  String get gameEasy => _t('Oson', 'Легко', 'Easy');
  String get gameMedium => _t("O'rta", 'Средне', 'Medium');
  String get gameHard => _t('Qiyin', 'Сложно', 'Hard');
  String get gameMoves => _t('qadam', 'ходов', 'moves');
  String get gameCongrats => _t('Tabriklaymiz! 🎉', 'Поздравляем! 🎉', 'Congratulations! 🎉');
  String get gameFoundAllPairs => _t('Siz barcha juftliklarni topdingiz!', 'Вы нашли все пары!', 'You matched all pairs!');
  String get gameMovesLabel => _t('Qadamlar', 'Ходы', 'Moves');
  String get gameTimeLabel => _t('Vaqt', 'Время', 'Time');
  String get gameStarsLabel => _t('Yulduzlar', 'Звёзды', 'Stars');
  String get gamePlayAgain => _t("Qayta o'ynash", 'Играть снова', 'Play again');
  String get gameMathTitle => _t('Matematik Tezlik', 'Математический спринт', 'Math Speed');
  String get gameMathDesc => _t("60 soniyada imkon qadar ko'p\nmasalalarni yeching!", 'Решите как можно больше примеров\nза 60 секунд!', 'Solve as many problems as you can\nin 60 seconds!');
  String gameBestScore(int s) => _t('Eng yaxshi: $s', 'Рекорд: $s', 'Best: $s');
  String gameGamesPlayed(int n) => _t("🎮 $n o'yin", '🎮 $n игр', '🎮 $n games');
  String get gameCorrect => _t("✅ To'g'ri!", '✅ Верно!', '✅ Correct!');
  String get gameWrong => _t("❌ Noto'g'ri!", '❌ Неверно!', '❌ Wrong!');
  String get gameTimeUp => _t('Vaqt tugadi!', 'Время вышло!', "Time's up!");
  String get gameScoreLabel => _t('Ball', 'Очки', 'Score');
  String get gameCorrectLabel => _t("To'g'ri", 'Верно', 'Correct');
  String get gameAccuracyLabel => _t('Aniqlik', 'Точность', 'Accuracy');
  String get gameMaxLevelLabel => _t('Max daraja', 'Макс. уровень', 'Max level');

  // ── IRON DISCIPLINE (TEMIR INTIZOM / LOCK MODE) ──
  String get ironLockTitle => _t('Temir Intizom (Qulf rejimi)', 'Железная дисциплина (Блокировка)', 'Iron Discipline (Lock Mode)');
  String get ironLockShort => _t('Temir Intizom', 'Блокировка', 'Iron Lock');
  String get ironLockDesc => _t("Vazifa tugamaguncha ilovadan chiqish va to'xtatish bloklanadi (+15 🪙 bonus)", 'Блокирует выход и паузу до конца фокуса (+15 🪙 бонус)', 'Locks app exit & pause until focus ends (+15 🪙 bonus)');
  String get ironLockActiveBanner => _t('🔒 TEMIR INTIZOM FAOL — CHIQISH BLOKLANGAN', '🔒 ЖЕЛЕЗНАЯ ДИСЦИПЛИНА — ВЫХОД ЗАБЛОКИРОВАН', '🔒 IRON LOCK ACTIVE — EXIT BLOCKED');
  String get ironLockBackBlocked => _t("🔒 Temir intizom faol! Vazifa tugamaguncha ilovadan chiqib bo'lmaydi.", '🔒 Блокировка активна! Дождитесь окончания таймера.', '🔒 Iron Lock is active! Finish your focus session first.');
  String get ironLockSelectTaskTitle => _t('🔒 Vazifani belgilang', '🔒 Выберите задачу', '🔒 Set Your Task');
  String get ironLockSelectTaskSub => _t("Temir intizom rejimida aniq vazifa bo'lishi shart. Ro'yxatdan tanlang yoki yangisini yozing — taymer 00:00 bo'lmaguncha ilovadan chiqib bo'lmaydi!", 'В режиме железной дисциплины нужна конкретная цель. Выберите задачу или напишите новую — до 00:00 выход будет заблокирован!', 'Iron Discipline requires a clear goal. Pick an existing task or write a new one — exiting is locked until 00:00!');
  String get ironLockNewTaskHint => _t('Yangi vazifa nomini yozing...', 'Введите новую задачу...', 'Type a new task...');
  String get ironLockStartBtn => _t('🔒 Qulflab boshlash!', '🔒 Заблокировать и начать!', '🔒 Lock & Start!');
  String get ironLockEmergencyBtn => _t('Favqulodda chiqish', 'Экстренный выход', 'Emergency exit');
  String get ironLockSurrenderTitle => _t("⚠️ Taslim bo'lasizmi?", '⚠️ Сдаётесь?', '⚠️ Give up now?');
  String ironLockSurrenderDesc(int penalty) => _t(
    "Qulfni vaqtidan oldin yechish uchun quyidagi qisqa jumlani yozing.\nJarima: -$penalty 🪙 tanga va seans bekor qilinadi.",
    "Чтобы снять блокировку досрочно, введите короткую фразу ниже.\nШтраф: -$penalty 🪙 монет, сеанс отменяется.",
    "To unlock early, type the short phrase below.\nPenalty: -$penalty 🪙 coins and session is cancelled.",
  );
  String get ironLockSurrenderNoCoins => _t(
    "Tangangiz yo'q — tanga yechilmaydi, faqat bu seans bekor qilinadi.",
    "Монет нет — штраф не спишется, отменится только текущий сеанс.",
    "You have 0 coins — no coins will be deducted, only this session will end.",
  );
  String ironLockSurrenderPartialCoins(int coins) => _t(
    "Jarima: -$coins 🪙 (mavjud tangalaringiz) va seans bekor qilinadi.",
    "Штраф: -$coins 🪙 (все имеющиеся монеты), сеанс отменяется.",
    "Penalty: -$coins 🪙 (your available coins) and session is cancelled.",
  );
  String get ironLockPhrase => _t(
    'men taslimman',
    'я сдаюсь',
    'i give up',
  );
  String get ironLockPhraseMatched => _t(
    '✅ Mos keldi — qulfni ochishingiz mumkin!',
    '✅ Совпало — можно разблокировать!',
    '✅ Matched — you can unlock now!',
  );
  String get ironLockPhraseNotMatched => _t(
    "Yuqoridagi so'zni aniq yozing",
    'Введите фразу точно как выше',
    'Type the exact phrase above',
  );
  String get ironLockUrgentTitle => _t(
    'Shoshilinch vaziyatmi? (Klaviaturasiz)',
    'Срочная ситуация? (Без ввода)',
    'Urgent situation? (No typing)',
  );
  String get ironLockUrgentStartBtn => _t(
    '⏳ 10 soniya kutib chiqish',
    '⏳ Подождать 10 сек и выйти',
    '⏳ Wait 10s to unlock',
  );
  String ironLockUrgentCountdown(int sec) => _t(
    '⏳ Qulf ochilishiga $sec soniya...',
    '⏳ Разблокировка через $sec сек...',
    '⏳ Unlocking in $sec s...',
  );
  String get ironLockUrgentUnlockNow => _t(
    '🔓 Hozir qulfni ochish',
    '🔓 Разблокировать сейчас',
    '🔓 Unlock now',
  );
  String get ironLockInputHint => _t('Jumlani shu yerga yozing...', 'Введите фразу здесь...', 'Type the phrase here...');
  String get ironLockConfirmUnlock => _t('Jarima bilan qulfni ochish', 'Снять блокировку со штрафом', 'Pay penalty & unlock');
  String ironLockPenaltyApplied(int coins) => _t('Qulf ochildi. Jarima: -$coins 🪙', 'Блокировка снята. Штраф: -$coins 🪙', 'Unlocked. Penalty: -$coins 🪙');
  String ironLockBonusEarned(int coins) => _t('🏆 Temir intizom bonusi: +$coins 🪙 tanga!', '🏆 Бонус железной дисциплины: +$coins 🪙 монет!', '🏆 Iron Discipline bonus: +$coins 🪙 coins!');
  String get ironLockEscapeAlertTitle => _t('🚨 Diqqat qulflangan! Ilovaga qayting!', '🚨 Фокус заблокирован! Вернитесь!', '🚨 Focus Locked! Return now!');
  String get ironLockEscapeAlertBody => _t('Temir intizom rejimi hali tugamadi — vazifangiz sizni kutmoqda!', 'Сеанс железной дисциплины ещё не завершён — вернитесь к задаче!', 'Your locked focus session is still running — return to your task!');

  String notifRemainingBody(int remaining) => _t(
    'Hali $remaining ta pomodoro qoldi! Davom eting!',
    'Осталось ещё $remaining помидоро! Продолжайте!',
    '$remaining pomodoros remaining! Keep going!',
  );
  String get notifGoalReachedTitle => _t('🎉 Barakalla!', '🎉 Поздравляем!', '🎉 Congratulations!');
  String notifGoalReachedBody(int count) => _t(
    'Bugungi maqsadga erishdingiz! $count pomodoro!',
    'Дневная цель достигнута! $count помидоро!',
    'Daily goal reached! $count pomodoros!',
  );

  // ── LEVEL NAMES ──
  List<String> get levelNames => [
    _t('Yangi boshlovchi', 'Новичок', 'Beginner'),
    _t("O'quvchi", 'Студент', 'Student'),
    _t('Ishchan', 'Трудяга', 'Hardworker'),
    _t('Professional', 'Профессионал', 'Professional'),
    _t('Mutaxassis', 'Эксперт', 'Expert'),
    _t('Master', 'Мастер', 'Master'),
    _t('Grandmaster', 'Грандмастер', 'Grandmaster'),
    _t('Legenda', 'Легенда', 'Legend'),
    _t('Afsonaviy', 'Мифический', 'Mythical'),
    _t('Immortal', 'Бессмертный', 'Immortal'),
  ];

  // ── MUSIC, STREAK & ACHIEVEMENTS SCREENS ──
  String get statsTabOverview => _t('Tahlil', 'Обзор', 'Overview');
  String get statsTabStreak => _t('Streak', 'Серия', 'Streak');
  String get statsTabAwards => _t('Nishonlar', 'Награды', 'Awards');

  String get musicTitle => _t('🎵 Fokus Musiqasi', '🎵 Музыка фокуса', '🎵 Focus Music');
  String get musicSubtitle => _t('Konsentratsiyangizni oshiring', 'Повысьте концентрацию', 'Boost your concentration');
  String get musicVolume => _t('Ovoz balandligi', 'Громкость', 'Volume');
  String get musicNowPlaying => _t('Ijro etilmoqda', 'Сейчас играет', 'Now playing');
  String get musicTip => _t(
    'Taymer yonganda tanlangan musiqa avtomatik boshlanadi. Tanaffus paytida ham tinglashingiz mumkin.',
    'Выбранная музыка автоматически включается с таймером. Можно слушать и во время перерыва.',
    'Selected music starts automatically with the focus timer. You can also listen anytime.',
  );
  String get settingsFocusMusicTitle => _t('Fokus musiqasi', 'Музыка фокуса', 'Focus music');
  String get settingsFocusMusicSub => _t('Lo-Fi, yomg\'ir, o\'rmon va balandlik sozlamalari', 'Lo-Fi, дождь, лес и громкость', 'Lo-Fi, rain, forest & volume');

  String get streakDaysSubtitle => _t('kun streak', 'дней подряд', 'day streak');
  String get streakCurrent => _t('Joriy', 'Текущая', 'Current');
  String get streakRecord => _t('Rekord', 'Рекорд', 'Best');
  String get streakCoins => _t('Tangalar', 'Монеты', 'Coins');
  String get streakLast7Days => _t("So'nggi 7 kun", 'Последние 7 дней', 'Last 7 days');
  String get streakStartCta => _t('Hozir birinchi pomodoroni boshlash! 🍅', 'Начать первый помидоро сейчас! 🍅', 'Start your first pomodoro now! 🍅');
  String get streakMsg0 => _t("Bugun boshlang! Birinchi qadam eng muhimi 🌱", 'Начните сегодня! Первый шаг самый важный 🌱', 'Start today! The first step is most important 🌱');
  String get streakMsg1to6 => _t("Zo'r boshladingiz! Davom eting 💪", 'Отличное начало! Продолжайте 💪', 'Great start! Keep going 💪');
  String get streakMsg7to13 => _t('Bir hafta! Siz ajoyibsiz 🌟', 'Целая неделя! Вы молодец 🌟', 'One week! You are amazing 🌟');
  String get streakMsg14to29 => _t("Ikki hafta+ streak! Legenda yo'lida 🏆", 'Две недели+! На пути к легенде 🏆', '2+ weeks streak! On the road to legend 🏆');
  String get streakMsg30Plus => _t('30+ kun! Siz haqiqiy intizom namunasisiz 👑', '30+ дней! Образец железной дисциплины 👑', '30+ days! True master of discipline 👑');

  String get awardsTitle => _t('Nishonlar 🏅', 'Награды 🏅', 'Awards 🏅');
  String get awardsBanner => _t("Barcha nishonlarni to'plang va legenda bo'ling! 🏆", 'Соберите все награды и станьте легендой! 🏆', 'Collect all awards and become a legend! 🏆');
  String get awardsRewardTip => _t('Har bir yangi nishon: +10 🪙 tanga mukofot', 'Каждая новая награда: +10 🪙 монет', 'Each new award grants: +10 🪙 coins');
  String awardsCoinsEarned(int coins) => _t('$coins tanga nishonlardan', '$coins монет за награды', '$coins coins from awards');
  String get awardsUnlockedBadge => _t("✅ Qo'lga kiritildi!", '✅ Получено!', '✅ Unlocked!');

  // ── STAGE 2: THEMES, CHARTS & HOME WIDGET ──
  String get settingsAccentColor => _t('Asosiy rang', 'Основной цвет', 'Accent color');
  String get settingsAmoledDark => _t('AMOLED qora fon', 'AMOLED чёрный фон', 'AMOLED pure black');
  String get settingsAmoledDarkSub => _t('Qorong\'i rejimda to\'liq qora (batareyani tejaydi)', 'Чистый чёрный в тёмной теме (экономия заряда)', 'Pure black background in dark mode');
  String get accentRed => _t('Qizil', 'Красный', 'Red');
  String get accentBlue => _t("Ko'k", 'Синий', 'Blue');
  String get accentGreen => _t('Yashil', 'Зелёный', 'Green');
  String get accentPurple => _t('Binafsha', 'Фиолетовый', 'Purple');
  String get accentOrange => _t('Oltin', 'Оранжевый', 'Amber');
  String get accentTeal => _t('Moviy', 'Бирюзовый', 'Teal');

  String get statsActivityChart => _t('📊 Faollik grafigi', '📊 График активности', '📊 Activity Chart');
  String get statsBarWeekly => _t('7 kun', '7 дней', '7 days');
  String get statsBarMonthly => _t('30 kun', '30 дней', '30 days');
  String get statsProductivityTitle => _t('⚡ Eng samarali vaqt', '⚡ Пик продуктивности', '⚡ Peak Productivity');
  String get statsBestWeekday => _t('Eng faol kun', 'Лучший день', 'Best weekday');
  String get statsBestHour => _t('Eng samarali soat', 'Лучший час', 'Peak hour');
  String get statsDailyAvg => _t("Kunlik o'rtacha", 'В среднем в день', 'Daily average');
  String get statsNoHourlyDataYet => _t('Hali aniqlanmadi', 'Пока нет данных', 'Not enough data');
  List<String> get fullDayNames {
    switch (lang) {
      case AppLanguage.uz:
        return ['Dushanba', 'Seshanba', 'Chorshanba', 'Payshanba', 'Juma', 'Shanba', 'Yakshanba'];
      case AppLanguage.ru:
        return ['Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье'];
      case AppLanguage.en:
        return ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    }
  }

  String get settingsWidgetSection => _t('📱 Uy ekrani Widgeti', '📱 Виджет на главный экран', '📱 Home Screen Widget');
  String get settingsWidgetPinTitle => _t("Uy ekraniga mini taymer qo'shish", 'Добавить мини-таймер на экран', 'Add mini timer to Home Screen');
  String get settingsWidgetPinSub => _t('Ilovani ochmasdan statistikani ko\'rish va tez boshlash', 'Быстрый запуск фокуса и статистика с рабочего стола', 'Quick start focus & view progress from home screen');
  String get settingsWidgetAdded => _t('📱 Widget so\'rovi yuborildi! Uy ekraningizni tekshiring.', '📱 Запрос на виджет отправлен! Проверьте главный экран.', '📱 Widget prompt sent! Check your home screen.');
  String get settingsWidgetManualHint => _t("Uy ekranini bosib turing → Widgetlar → Pomidora ni tanlang!", 'Удерживайте главный экран → Виджеты → Pomidora!', 'Long press Home Screen → Widgets → Pick Pomidora!');
  String get widgetReadyStatus => _t('Fokusga tayyor', 'Готов к фокусу', 'Ready to focus');
  String get widgetRunningStatus => _t('Diqqat davom etmoqda', 'Идёт фокус', 'Focus running');
  String get widgetStartBtn => _t('▶ Boshlash', '▶ Старт', '▶ Start');

  // ── STAGE 3: DND & LEADERBOARD ──
  String get settingsAutoDnd => _t('Avtomatik "Bezovta qilmang"', 'Авто «Не беспокоить»', 'Auto Do Not Disturb');
  String get settingsAutoDndSub => _t('Fokus vaqtida bildirishnomalarni ovozsiz qiladi', 'Отключает звук уведомлений во время фокуса', 'Silences distracting alerts during focus');
  String get dndPermissionTitle => _t('🔕 DND ruxsati kerak', '🔕 Нужен доступ к DND', '🔕 DND Permission Needed');
  String get dndPermissionBody => _t(
    'Taymer yonganda telefon xabarlarini avtomatik ovozsiz qilish uchun Android sozlamalarida Pomidora ilovasiga "Bezovta qilmang" ruxsatini bering.',
    'Чтобы автоматически включать «Не беспокоить» во время фокуса, разрешите доступ для Pomidora в настройках Android.',
    'Allow Do Not Disturb access for Pomidora in Android settings so focus sessions silence distractions automatically.',
  );
  String get dndOpenSettings => _t('Sozlamalarni ochish', 'Открыть настройки', 'Open Settings');

  String get statsTabLeaderboard => _t('Reyting', 'Топ', 'Ranks');
  String get leaderboardTitle => _t('🏆 Haftalik Reyting', '🏆 Рейтинг недели', '🏆 Weekly Leaderboard');
  String get leaderboardGlobalTab => _t('🌍 Umumiy', '🌍 Общий', '🌍 Global');
  String get leaderboardFriendsTab => _t('👥 Do\'stlar', '👥 Друзья', '👥 Friends');
  String get leaderboardWeeklySuffix => _t('haftalik', 'за неделю', 'this week');
  String get leaderboardMyCode => _t('Mening do\'st kodim', 'Мой код друга', 'My friend code');
  String get leaderboardCodeCopied => _t('Do\'st kodi nusxalandi! 📋', 'Код друга скопирован! 📋', 'Friend code copied! 📋');
  String get leaderboardAddFriend => _t('Do\'st qo\'shish', 'Добавить друга', 'Add friend');
  String get leaderboardAddFriendHint => _t('Masalan: POM-4829', 'Например: POM-4829', 'E.g.: POM-4829');
  String get leaderboardFriendAdded => _t('Do\'st qo\'shildi! 🤝', 'Друг добавлен! 🤝', 'Friend added! 🤝');
  String get leaderboardFriendNotFound => _t('Bu kod bilan foydalanuvchi topilmadi (yoki hali tarmoqqa kirmagan)', 'Пользователь с этим кодом не найден', 'No user found with this code');
  String get leaderboardGuestNotice => _t('Mehmon rejimi: real raqobat va do\'stlar uchun Google bilan kiring', 'Гостевой режим: войдите через Google для реального рейтинга', 'Guest mode: sign in with Google for live cloud rankings');
  String get leaderboardEmptyFriends => _t('Hali do\'stlar yo\'q. Yuqoridagi tugma orqali do\'stingiz kodini kiriting!', 'Друзей пока нет. Добавьте друга по коду выше!', 'No friends yet. Add a friend using their code above!');
  String get leaderboardYouBadge => _t('Siz', 'Вы', 'You');
  String get leaderboardDefaultName => _t('Fokus ustasi', 'Мастер фокуса', 'Focus Master');

  // ── GENERAL ──
  String get yes => _t('Ha', 'Да', 'Yes');
  String get no => _t("Yo'q", 'Нет', 'No');
  String get ok => _t('OK', 'OK', 'OK');
  String get close => _t('Yopish', 'Закрыть', 'Close');
  String get edit => _t('Tahrirlash', 'Редактировать', 'Edit');
  String get delete => _t("O'chirish", 'Удалить', 'Delete');
  String get add => _t("Qo'shish", 'Добавить', 'Add');
  String get save => _t('Saqlash', 'Сохранить', 'Save');
  String get cancel => _t('Bekor qilish', 'Отмена', 'Cancel');
  String get confirm => _t('Tasdiqlash', 'Подтвердить', 'Confirm');
  String get completed => _t('Bajarildi', 'Выполнено', 'Completed');
  String get active => _t('Faol', 'Активный', 'Active');
  String get noData => _t("Ma'lumot yo'q", 'Нет данных', 'No data');
  String get pomodoroShort => _t('🍅', '🍅', '🍅');

  // ── MOTIVATIONAL QUOTES ──
  List<String> get motivationalQuotes {
    switch (lang) {
      case AppLanguage.uz:
        return [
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
        ];
      case AppLanguage.ru:
        return [
          "Маленькие шаги ведут к большим результатам 🚀",
          "Сегодняшний труд — завтрашний успех 💪",
          "Ваше внимание — ваш главный инструмент 🎯",
          "Каждый помидор — новая возможность 🍅",
          "Терпение и труд всё перетрут 🌟",
          "Вы на шаг ближе к цели ✨",
          "Используйте время мудро, результаты придут 📈",
          "Начните сейчас, не позже ⚡",
          "Ваш потенциал безграничен 🌊",
          "Отдых — тоже часть успеха ☕",
          "Сосредоточьтесь — результаты придут сами 🔥",
          "То, что вы учите сегодня — ваша сила завтра 📚",
          "Последовательность — ключ к успеху 🔑",
          "Каждая минута важна 🕐",
          "Вы можете это сделать! 💎",
        ];
      case AppLanguage.en:
        return [
          "Small steps lead to big results 🚀",
          "Today's effort is tomorrow's success 💪",
          "Your focus is your most powerful tool 🎯",
          "Every pomodoro is a new opportunity 🍅",
          "Patience conquers all obstacles 🌟",
          "You're one step closer to your goal ✨",
          "Use your time wisely, results will follow 📈",
          "Start now, not later ⚡",
          "Your potential is limitless 🌊",
          "Rest is also part of success ☕",
          "Stay focused — results will come naturally 🔥",
          "What you learn today is your strength tomorrow 📚",
          "Consistency is the key to success 🔑",
          "Every minute matters 🕐",
          "You can do it! 💎",
        ];
    }
  }

  // ── HELPER ──
  String _t(String uz, String ru, String en) {
    switch (lang) {
      case AppLanguage.uz: return uz;
      case AppLanguage.ru: return ru;
      case AppLanguage.en: return en;
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PROVIDER
// ═══════════════════════════════════════════════════════════════════════════════

final l10nProvider = Provider<AppLocalizations>((ref) {
  final lang = ref.watch(appLanguageProvider);
  return AppLocalizations(lang);
});
