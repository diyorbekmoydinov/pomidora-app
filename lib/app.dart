import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'providers/settings_provider.dart';
import 'providers/profile_provider.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';

class PomodoroApp extends ConsumerWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final accentColor = ref.watch(accentColorProvider);
    final amoledDark = ref.watch(amoledDarkProvider);
    final onboardingCompleted =
        ref.watch(profileProvider.select((p) => p.onboardingCompleted));
    final isGuest = ref.watch(profileProvider.select((p) => p.isGuest));
    final isSyncing = ref.watch(authSyncingProvider);

    Widget homeWidget;
    if (!onboardingCompleted) {
      homeWidget = const OnboardingScreen();
    } else if (isSyncing) {
      homeWidget = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (isGuest) {
      homeWidget = const HomeScreen();
    } else {
      final authState = ref.watch(authStateProvider);
      homeWidget = authState.when(
        data: (user) => user != null ? const HomeScreen() : const LoginScreen(),
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (_, __) => const LoginScreen(),
      );
    }

    return MaterialApp(
      title: 'Pomidora',
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.buildLight(accentColor),
      darkTheme: AppTheme.buildDark(accentColor, amoled: amoledDark),
      home: homeWidget,
    );
  }
}
