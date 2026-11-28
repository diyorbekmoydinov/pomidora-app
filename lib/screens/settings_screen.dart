import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../core/l10n.dart';
import '../core/storage_service.dart';
import '../models/app_settings.dart';
import '../providers/settings_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/task_provider.dart';
import '../providers/habits_provider.dart';
import '../providers/timer_provider.dart';
import '../providers/today_stats_provider.dart';
import '../core/sound_service.dart';
import '../services/auth_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/dnd_service.dart';
import '../services/home_widget_service.dart';
import '../services/leaderboard_service.dart';
import '../services/notification_service.dart';
import '../screens/music_screen.dart';
import '../widgets/settings_components.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(l10nProvider);

    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsTitle,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.settingsSubtitle,
                    style: TextStyle(fontSize: 14, color: context.textMuted),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Container(
                height: 50,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.cardElevated,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                      color: context.accent.withValues(alpha: 0.14)),
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    color: context.accent,
                    borderRadius: BorderRadius.circular(21),
                    boxShadow: [
                      BoxShadow(
                        color: context.accent.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: context.textMuted,
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14),
                  unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 14),
                  tabs: [
                    Tab(text: l10n.navTimer),
                    Tab(text: l10n.settingsNotifTab),
                    Tab(text: l10n.settingsGeneralTab),
                  ],
                ),
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  _TimerTab(),
                  _AlertsTab(),
                  _GeneralTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerTab extends ConsumerWidget {
  const _TimerTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(l10nProvider);
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SectionTitle(title: l10n.settingsTimerSection),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            DurationSlider(
              label: l10n.settingsFocusLabel,
              value: settings.focusMinutes,
              min: 5,
              max: 180,
              suffix: l10n.settingsMinutes,
              activeColor: AppColors.focusStart,
              onChanged: (v) => settingsNotifier.setFocusMinutes(v),
            ),
            Divider(color: context.dividerColor, height: 24),
            DurationSlider(
              label: l10n.settingsShortBreakLabel,
              value: settings.shortBreakMinutes,
              min: 1,
              max: 15,
              suffix: l10n.settingsMinutes,
              activeColor: AppColors.shortBreakStart,
              onChanged: (v) => settingsNotifier.setShortBreakMinutes(v),
            ),
            Divider(color: context.dividerColor, height: 24),
            DurationSlider(
              label: l10n.settingsLongBreakLabel,
              value: settings.longBreakMinutes,
              min: 5,
              max: 30,
              suffix: l10n.settingsMinutes,
              activeColor: AppColors.longBreakStart,
              onChanged: (v) => settingsNotifier.setLongBreakMinutes(v),
            ),
            Divider(color: context.dividerColor, height: 24),
            DurationSlider(
              label: l10n.settingsSessionsLabel,
              value: settings.sessionsBeforeLongBreak,
              min: 2,
              max: 6,
              suffix: l10n.settingsPcs,
              activeColor: AppColors.primary,
              onChanged: (v) => settingsNotifier.setSessionsBeforeLongBreak(v),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SectionTitle(title: l10n.settingsDailyGoalSection),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            DurationSlider(
              label: l10n.settingsDailyGoalLabel,
              value: settings.dailyGoal,
              min: 1,
              max: 20,
              suffix: '🍅',
              activeColor: AppColors.success,
              onChanged: (v) => settingsNotifier.setDailyGoal(v),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SectionTitle(title: l10n.settingsAutostartSection),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            SettingSwitch(
              icon: Icons.coffee_rounded,
              title: l10n.settingsAutostartBreak,
              subtitle: '',
              value: settings.autoStartBreak,
              onChanged: (v) => settingsNotifier.setAutoStartBreak(v),
            ),
            Divider(color: context.dividerColor, height: 1),
            SettingSwitch(
              icon: Icons.play_arrow_rounded,
              title: l10n.settingsAutostartFocus,
              subtitle: '',
              value: settings.autoStartFocus,
              onChanged: (v) => settingsNotifier.setAutoStartFocus(v),
            ),
            Divider(color: context.dividerColor, height: 1),
            SettingSwitch(
              icon: Icons.lock_outline_rounded,
              title: l10n.settingsStrictMode,
              subtitle: l10n.settingsStrictModeDesc,
              value: settings.strictModeEnabled,
              onChanged: (v) => settingsNotifier.setStrictModeEnabled(v),
            ),
            Divider(color: context.dividerColor, height: 1),
            SettingSwitch(
              icon: Icons.shield_rounded,
              title: l10n.ironLockTitle,
              subtitle: l10n.ironLockDesc,
              value: settings.ironLockEnabled,
              onChanged: (v) => settingsNotifier.setIronLockEnabled(v),
            ),
            if (!kIsWeb && Platform.isAndroid) ...[
              Divider(color: context.dividerColor, height: 1),
              SettingSwitch(
                icon: Icons.do_not_disturb_on_rounded,
                title: l10n.settingsAutoDnd,
                subtitle: l10n.settingsAutoDndSub,
                value: settings.autoDndEnabled,
                onChanged: (v) async {
                  if (!v) {
                    await settingsNotifier.setAutoDndEnabled(false);
                    await DndService.disableIfWasEnabled();
                    return;
                  }
                  final granted = await DndService.hasPermission();
                  if (granted) {
                    await settingsNotifier.setAutoDndEnabled(true);
                    return;
                  }
                  if (context.mounted) {
                    final open = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l10n.dndPermissionTitle),
                        content: Text(l10n.dndPermissionBody),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(l10n.cancel),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text(l10n.dndOpenSettings),
                          ),
                        ],
                      ),
                    );
                    if (open == true) {
                      await DndService.openPermissionSettings();
                      final grantedNow = await DndService.hasPermission();
                      await settingsNotifier.setAutoDndEnabled(grantedNow);
                    }
                  }
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _AlertsTab extends ConsumerWidget {
  const _AlertsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(l10nProvider);
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SectionTitle(title: l10n.settingsNotifSection),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            SettingSwitch(
              icon: Icons.music_note_rounded,
              title: l10n.settingsSound,
              subtitle: '',
              value: settings.soundEnabled,
              onChanged: (v) => settingsNotifier.setSoundEnabled(v),
            ),
            if (settings.soundEnabled) ...[
              Divider(color: context.dividerColor, height: 1),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.library_music_rounded,
                            color: AppColors.primaryLight, size: 22),
                        const SizedBox(width: 16),
                        Text(
                          l10n.settingsSoundType,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: TimerSound.values.map((sound) {
                        final isSelected = settings.selectedSound == sound;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: GestureDetector(
                              onTap: () {
                                settingsNotifier.setSelectedSound(sound);
                                SoundService.previewSound(sound);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                          .withValues(alpha: 0.15)
                                      : context.cardElevated,
                                  borderRadius: BorderRadius.circular(10),
                                  border: isSelected
                                      ? Border.all(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.4))
                                      : null,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      sound.emoji,
                                      style: const TextStyle(fontSize: 18),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      sound.getLabel(l10n),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.primary
                                            : context.textMuted,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
            Divider(color: context.dividerColor, height: 1),
            SettingSwitch(
              icon: Icons.vibration_rounded,
              title: l10n.settingsVibration,
              subtitle: '',
              value: settings.vibrationEnabled,
              onChanged: (v) => settingsNotifier.setVibration(v),
            ),
            Divider(color: context.dividerColor, height: 1),
            SettingSwitch(
              icon: Icons.notifications_rounded,
              title: l10n.settingsNotifEnabled,
              subtitle: '',
              value: settings.notificationsEnabled,
              onChanged: (v) => settingsNotifier.setNotifications(v),
            ),
            Divider(color: context.dividerColor, height: 1),
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MusicScreen()),
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    const Icon(Icons.headphones_rounded,
                        color: AppColors.shortBreakStart, size: 22),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsFocusMusicTitle,
                            style: TextStyle(
                              color: context.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            settings.ambientSound == AmbientSound.none
                                ? l10n.settingsFocusMusicSub
                                : '${settings.ambientSound.emoji} ${settings.ambientSound.getLabel(l10n)} · ${(settings.ambientVolume * 100).round()}%',
                            style: TextStyle(
                              color: settings.ambientSound == AmbientSound.none
                                  ? context.textMuted
                                  : AppColors.shortBreakStart,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        color: context.textMuted),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SectionTitle(title: l10n.settingsReminderEnabled),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            SettingSwitch(
              icon: Icons.alarm_rounded,
              title: l10n.settingsReminderEnabled,
              subtitle: '',
              value: settings.reminderEnabled,
              onChanged: (v) => settingsNotifier.setReminderEnabled(v),
            ),
            if (settings.reminderEnabled) ...[
              Divider(color: context.dividerColor, height: 1),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined,
                            color: AppColors.warning, size: 22),
                        const SizedBox(width: 16),
                        Text(
                          l10n.settingsReminderInterval,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final mins in [30, 60, 120, 180])
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              child: GestureDetector(
                                onTap: () => settingsNotifier
                                    .setReminderInterval(mins),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: settings.reminderIntervalMinutes ==
                                            mins
                                        ? AppColors.primary
                                            .withValues(alpha: 0.15)
                                        : context.cardElevated,
                                    borderRadius: BorderRadius.circular(10),
                                    border: settings.reminderIntervalMinutes ==
                                            mins
                                        ? Border.all(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.4))
                                        : null,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        mins < 60 ? '$mins' : '${mins ~/ 60}',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color:
                                              settings.reminderIntervalMinutes ==
                                                      mins
                                                  ? AppColors.primary
                                                  : context.textMuted,
                                        ),
                                      ),
                                      Text(
                                        mins < 60
                                            ? l10n.settingsMinutesShort
                                            : l10n.settingsHoursShort,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: context.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _GeneralTab extends ConsumerWidget {
  const _GeneralTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(l10nProvider);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(profileProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SectionTitle(title: l10n.settingsAppearanceSection),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            ThemeSelector(
              currentMode: settings.themeMode,
              onChanged: (mode) => settingsNotifier.setThemeMode(mode),
            ),
            Divider(color: context.dividerColor, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.palette_rounded,
                          color: context.accent, size: 22),
                      const SizedBox(width: 14),
                      Text(
                        l10n.settingsAccentColor,
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${settings.accentColor.emoji} ${settings.accentColor.getLabel(l10n)}',
                        style: TextStyle(
                          color: context.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: AppThemeAccent.values.map((accent) {
                      final selected = settings.accentColor == accent;
                      return GestureDetector(
                        onTap: () {
                          AppHaptics.selection();
                          settingsNotifier.setAccentColor(accent);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: accent.gradient,
                            border: Border.all(
                              color: selected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color:
                                          accent.primary.withValues(alpha: 0.5),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: selected
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 20)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            Divider(color: context.dividerColor, height: 1),
            SettingSwitch(
              icon: Icons.dark_mode_rounded,
              title: l10n.settingsAmoledDark,
              subtitle: l10n.settingsAmoledDarkSub,
              value: settings.amoledDark,
              onChanged: (v) => settingsNotifier.setAmoledDark(v),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SectionTitle(title: l10n.settingsWidgetSection),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () async {
                AppHaptics.medium();
                await HomeWidgetService.syncFromStorage();
                final ok = await HomeWidgetService.requestPinWidget();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? l10n.settingsWidgetAdded
                            : l10n.settingsWidgetManualHint,
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Icon(Icons.widgets_rounded,
                        color: context.accent, size: 22),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsWidgetPinTitle,
                            style: TextStyle(
                              color: context.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.settingsWidgetPinSub,
                            style: TextStyle(
                              color: context.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.add_to_home_screen_rounded,
                        color: context.accent),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SectionTitle(title: l10n.settingsLanguageSection),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.language_rounded,
                      color: AppColors.primary, size: 22),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l10n.settingsLanguageLabel,
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  DropdownButton<AppLanguage>(
                    value: settings.language,
                    underline: const SizedBox(),
                    icon: Icon(Icons.arrow_drop_down_rounded,
                        color: context.textMuted),
                    items: AppLanguage.values.map((lang) {
                      return DropdownMenuItem(
                        value: lang,
                        child: Row(
                          children: [
                            Text(lang.flag,
                                style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Text(
                              lang.nativeName,
                              style: TextStyle(
                                color: context.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (lang) {
                      if (lang != null) settingsNotifier.setLanguage(lang);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SectionTitle(title: l10n.settingsProfileSection),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.person_rounded,
                      color: AppColors.primary, size: 22),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsProfileName,
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          profile.name.isEmpty ? l10n.noData : profile.name,
                          style: TextStyle(
                            color: context.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_rounded,
                        color: context.textMuted, size: 20),
                    onPressed: () =>
                        _showNameDialog(context, ref, profile.name),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SectionTitle(title: l10n.settingsAccountSection),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Icon(
                      profile.isGuest
                          ? Icons.no_accounts
                          : Icons.account_circle,
                      color: AppColors.primary,
                      size: 22),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.isGuest
                              ? l10n.settingsGuestMode
                              : l10n.settingsSignedIn,
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          profile.isGuest
                              ? l10n.settingsGuestSub
                              : l10n.settingsSignedInSub,
                          style: TextStyle(
                            color: context.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      if (profile.isGuest) {
                        await ref
                            .read(profileProvider.notifier)
                            .clearGuestMode();
                      } else {
                        await ref.read(authControllerProvider).signOut();
                      }
                    },
                    child: Text(
                      profile.isGuest
                          ? l10n.settingsSignIn
                          : l10n.settingsSignOut,
                      style: TextStyle(
                          color: profile.isGuest
                              ? AppColors.primary
                              : AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: context.dividerColor),
            InkWell(
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(20)),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const _PrivacyPolicyScreen()),
                );
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    const Icon(Icons.privacy_tip_outlined,
                        color: AppColors.primary, size: 22),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsPrivacyPolicy,
                            style: TextStyle(
                              color: context.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            l10n.settingsPrivacyPolicySub,
                            style: TextStyle(
                              color: context.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: context.textMuted),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        SectionTitle(title: l10n.settingsDangerZone),
        const SizedBox(height: 12),
        SettingsCard(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.delete_forever_rounded,
                      color: AppColors.error, size: 22),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsResetSection.replaceAll('⚠️ ', ''),
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          l10n.settingsResetConfirm,
                          style: TextStyle(
                            color: context.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showClearDataDialog(context, ref),
                    child: Text(
                      l10n.delete,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
            if (!profile.isGuest) ...[
              Divider(height: 1, color: context.dividerColor),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  children: [
                    const Icon(Icons.no_accounts_rounded,
                        color: AppColors.error, size: 22),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsDeleteAccount,
                            style: TextStyle(
                              color: context.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            l10n.settingsDeleteAccountDesc,
                            style: TextStyle(
                              color: context.textMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _showDeleteAccountDialog(context, ref),
                      child: Text(
                        l10n.delete,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 32),
        Center(
          child: Column(
            children: [
              Text(
                '🍅 Pomidora v2.4.1',
                style: TextStyle(
                  color: context.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.settingsFooter,
                style: TextStyle(
                  color: context.textMuted.withValues(alpha: 0.6),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),
      ],
    );
  }

  void _showNameDialog(BuildContext context, WidgetRef ref, String currentName) {
    final l10n = ref.read(l10nProvider);
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsProfileName),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.settingsProfileName,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              ref
                  .read(profileProvider.notifier)
                  .setName(controller.text.trim());
              Navigator.pop(ctx);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 350), controller.dispose);
    });
  }

  void _showClearDataDialog(BuildContext context, WidgetRef ref) {
    final l10n = ref.read(l10nProvider);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Text('⚠️', style: TextStyle(fontSize: 40)),
        title: Text(l10n.settingsResetSection.replaceAll('⚠️ ', '')),
        content: Text(l10n.settingsResetConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            onPressed: () async {
              final currentSettings = ref.read(settingsProvider);
              final wasGuest = ref.read(profileProvider).isGuest;

              ref.read(timerProvider.notifier).reset();
              await StorageService.clearAllData();
              await StorageService.saveSettings(AppSettings(
                language: currentSettings.language,
                themeMode: currentSettings.themeMode,
              ));
              await ref
                  .read(profileProvider.notifier)
                  .resetProfile(preserveGuest: true);

              ref.invalidate(settingsProvider);
              ref.invalidate(taskProvider);
              ref.invalidate(habitsProvider);
              ref.invalidate(dailyLogProvider);
              ref.invalidate(todayGoalProvider);
              ref.invalidate(todayStatsProvider);
              ref.invalidate(timerProvider);

              await HomeWidgetService.syncFromStorage(isRunning: false);
              await NotificationService.rescheduleReminders();
              if (!wasGuest) {
                CloudSyncService.backupToCloud();
                LeaderboardService.syncMyStats();
              }

              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.settingsResetDone)),
                );
              }
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    final l10n = ref.read(l10nProvider);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Text('🗑️', style: TextStyle(fontSize: 40)),
        title: Text(l10n.settingsDeleteAccount),
        content: Text(l10n.settingsDeleteAccountConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              final success =
                  await ref.read(authControllerProvider).deleteAccount();
              if (!success) {
                rootScaffoldMessengerKey.currentState?.showSnackBar(
                  SnackBar(
                    content: Text(l10n.settingsReauthError),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            child: Text(l10n.settingsDeleteAccount),
          ),
        ],
      ),
    );
  }
}

class _PrivacyPolicyScreen extends ConsumerWidget {
  const _PrivacyPolicyScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(l10nProvider);
    final sections = switch (l10n.lang) {
      AppLanguage.uz => const [
          (
            '1. Yig\'iladigan ma\'lumotlar',
            'Google yoki Apple orqali tizimga kirganingizda ism va elektron pochtangiz bulutli sinxronlash uchun saqlanadi. Shuningdek, pomodoro seanslari, vazifalar, odatlar va virtual bog\' natijalari saqlanadi. Mehmon rejimida barcha ma\'lumotlar faqat qurilmangizda saqlanadi.'
          ),
          (
            '2. Ma\'lumotlardan foydalanish',
            'Ma\'lumotlar faqat ilovaning asosiy funksiyalari — taymer statistikasi, yutuqlar va bir nechta qurilmalar o\'rtasida bulutli sinxronlash (Firebase Firestore) uchun ishlatiladi. Ma\'lumotlaringiz uchinchi shaxslarga sotilmaydi.'
          ),
          (
            '3. Xavfsizlik',
            'Barcha bulutli uzatmalar HTTPS/TLS shifrlash protokoli va Google Firebase xavfsizlik tizimi orqali himoyalangan.'
          ),
          (
            '4. Ma\'lumotlarni va hisobni o\'chirish',
            'Siz istalgan vaqtda Sozlamalar → Xavfli zona bo\'limidan lokal ma\'lumotlarni tozalashingiz yoki "Akkauntni o\'chirish" tugmasi orqali bulutdagi barcha ma\'lumotlaringiz va hisobingizni butunlay o\'chirib tashlashingiz mumkin.'
          ),
        ],
      AppLanguage.ru => const [
          (
            '1. Собираемые данные',
            'При входе через Google или Apple сохраняются имя и email для облачной синхронизации, а также статистика помидоро, задачи, привычки и прогресс виртуального сада. В гостевом режиме все данные хранятся только локально на устройстве.'
          ),
          (
            '2. Использование данных',
            'Данные используются исключительно для работы таймера, статистики и синхронизации между устройствами через Firebase Firestore и не передаются третьим лицам в рекламных целях.'
          ),
          (
            '3. Безопасность',
            'Передача данных защищена шифрованием HTTPS/TLS и инфраструктурой Google Firebase.'
          ),
          (
            '4. Удаление аккаунта и данных',
            'Вы можете в любой момент удалить локальные данные или полностью удалить свой аккаунт и облачные записи в разделе Настройки → Опасная зона → Удалить аккаунт.'
          ),
        ],
      AppLanguage.en => const [
          (
            '1. Information We Collect',
            'When you sign in with Google or Apple, we store your basic profile (name and email) along with your focus sessions, tasks, habits, and virtual garden progress for cloud sync. In Guest mode, all data stays strictly on your device.'
          ),
          (
            '2. How We Use Your Data',
            'Your data is used solely to provide timer analytics, gamification, and cross-device synchronization via Google Firebase Firestore. We never sell your personal data.'
          ),
          (
            '3. Data Security',
            'All cloud communications are encrypted in transit via HTTPS/TLS and secured by Firebase Authentication.'
          ),
          (
            '4. Account & Data Deletion',
            'You have full control over your data. At any time, go to Settings → Danger Zone to clear local data or tap "Delete account" to permanently erase your account and all cloud records.'
          ),
        ],
    };

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: Text(l10n.settingsPrivacyPolicy),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final (title, body) = sections[index];
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
