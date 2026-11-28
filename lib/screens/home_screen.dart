import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../core/l10n.dart';
import '../core/sound_service.dart';
import '../providers/habits_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/timer_provider.dart';
import '../providers/today_stats_provider.dart';
import '../services/cloud_sync_service.dart';
import '../services/lock_mode_service.dart';
import '../services/notification_service.dart';
import '../services/home_widget_service.dart';
import 'timer_screen.dart';
import 'tasks_screen.dart';
import 'daily_screen.dart';
import 'stats_screen.dart';
import 'settings_screen.dart';
import 'garden_screen.dart';

/// Asosiy ekran tab indeksini boshqaruvchi provider
final homeTabIndexProvider = StateProvider<int>((ref) => 0);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HomeWidgetService.initActionListener(_handleWidgetAction);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _syncHomeWidget();
      final pending = await HomeWidgetService.consumePendingAction();
      if (pending != null && mounted) {
        _handleWidgetAction(pending);
      }
    });
  }

  Future<void> _syncHomeWidget() async {
    final timerState = ref.read(timerProvider);
    final isFocusRunning =
        timerState.isRunning && timerState.mode == TimerMode.focus;
    final endMillis = isFocusRunning
        ? DateTime.now()
            .add(Duration(seconds: timerState.timeRemaining))
            .millisecondsSinceEpoch
        : 0;
    await HomeWidgetService.syncFromStorage(
      isRunning: isFocusRunning,
      endTimeMillis: endMillis,
    );
  }

  void _handleWidgetAction(String action) {
    if (!mounted) return;
    ref.read(homeTabIndexProvider.notifier).state = 0;
    if (action == 'start_focus') {
      final timerState = ref.read(timerProvider);
      final settings = ref.read(settingsProvider);
      if (!timerState.isRunning) {
        final notifier = ref.read(timerProvider.notifier);
        if (timerState.mode != TimerMode.focus) {
          notifier.setMode(TimerMode.focus);
        }
        // Agar Temir Intizom yoqilgan bo'lsa va vazifa tanlanmagan bo'lsa,
        // foydalanuvchi Timer ekranida vazifa tanlashi uchun avtomatik boshlamaymiz
        if (!settings.ironLockEnabled || timerState.activeTaskId != null) {
          notifier.start(locked: settings.ironLockEnabled);
        }
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final timerState = ref.read(timerProvider);
    final isLockedActive = timerState.isLocked && timerState.isRunning;

    if (state == AppLifecycleState.paused) {
      CloudSyncService.backupToCloud();
      if (isLockedActive) {
        // Agar foydalanuvchi qandaydir yo'l bilan ilovadan chiqishga urinsa — darhol ogohlantirish
        NotificationService.showLockEscapeWarning();
      } else {
        final settings = ref.read(settingsProvider);
        if (timerState.isRunning &&
            timerState.mode == TimerMode.focus &&
            settings.strictModeEnabled) {
          ref.read(timerProvider.notifier).pause();
          NotificationService.showStrictModeBrokenNotification();
        }
      }
    } else if (state == AppLifecycleState.resumed) {
      ref.read(timerProvider.notifier).resyncTimer();
      ref.read(todayStatsProvider.notifier).refresh();
      ref.read(dailyLogProvider.notifier).refreshIfToday();
      ref.read(todayGoalProvider.notifier).refresh();
      NotificationService.rescheduleReminders();
    }
  }

  final List<Widget> _screens = const [
    TimerScreen(),
    TasksScreen(),
    DailyScreen(),
    StatsScreen(),
    GardenScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    ref.watch(profileProvider);
    ref.watch(settingsProvider);
    final isLocked = ref.watch(
      timerProvider.select((s) => s.isLocked && s.isRunning),
    );
    final rawIndex = ref.watch(homeTabIndexProvider);
    final currentIndex = isLocked ? 0 : rawIndex;
    final l10n = ref.watch(l10nProvider);

    final navItems = [
      (Icons.timer_outlined, Icons.timer_rounded, l10n.navTimer, context.accent),
      (Icons.checklist_outlined, Icons.checklist_rounded, l10n.navTasks, AppColors.shortBreakStart),
      (Icons.calendar_today_outlined, Icons.calendar_today_rounded, l10n.navDaily, AppColors.success),
      (Icons.bar_chart_outlined, Icons.bar_chart_rounded, l10n.navStats, AppColors.longBreakStart),
      (Icons.local_florist_outlined, Icons.local_florist_rounded, l10n.navGarden, AppColors.warning),
      (Icons.settings_outlined, Icons.settings_rounded, l10n.navSettings, AppColors.primaryLight),
    ];

    return PopScope(
      canPop: !isLocked,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isLocked) {
          AppHaptics.heavy();
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.ironLockBackBlocked),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 2),
              ),
            );
        }
      },
      child: Scaffold(
        backgroundColor: context.bg,
        body: SafeArea(
          top: true,
          bottom: isLocked,
          child: IndexedStack(
            index: currentIndex,
            children: [
              for (int i = 0; i < _screens.length; i++)
                TickerMode(
                  enabled: currentIndex == i,
                  child: _screens[i],
                ),
            ],
          ),
        ),
        bottomNavigationBar:
            isLocked ? null : _buildNavBar(navItems, currentIndex),
      ),
    );
  }

  Widget _buildNavBar(
      List<(IconData, IconData, String, Color)> items, int currentIndex) {
    return Container(
      decoration: BoxDecoration(
        color: context.isDark ? AppColors.darkNavBar : AppColors.lightNavBar,
        border: Border(
          top: BorderSide(
            color: context.isDark
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.lightDivider,
            width: 0.5,
          ),
        ),
        boxShadow: context.isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: items.asMap().entries.map((e) {
              final i = e.key;
              final (icon, activeIcon, label, color) = e.value;
              return _NavItem(
                icon: icon,
                activeIcon: activeIcon,
                label: label,
                isActive: currentIndex == i,
                onTap: () {
                  AppHaptics.selection();
                  ref.read(homeTabIndexProvider.notifier).state = i;
                },
                activeColor: color,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color activeColor;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isActive
                ? activeColor.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  isActive ? activeIcon : icon,
                  key: ValueKey(isActive),
                  color: isActive ? activeColor : context.textMuted,
                  size: 22,
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? activeColor : context.textMuted,
                ),
                child: Text(label, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
