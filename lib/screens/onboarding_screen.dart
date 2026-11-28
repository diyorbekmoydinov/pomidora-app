import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../core/l10n.dart';
import '../providers/profile_provider.dart';
import '../providers/settings_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  final VoidCallback? onCompleted;

  const OnboardingScreen({super.key, this.onCompleted});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  final _nameController = TextEditingController();
  int _selectedGoal = DefaultDurations.dailyGoal;
  AppLanguage _selectedLang = AppLanguage.uz;
  bool _isCompleting = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      _complete();
    }
  }

  Future<void> _complete() async {
    if (_isCompleting) return;
    _isCompleting = true;
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      await ref.read(profileProvider.notifier).setName(name);
    }
    await ref.read(settingsProvider.notifier).setDailyGoal(_selectedGoal);
    await ref.read(profileProvider.notifier).completeOnboarding();
    widget.onCompleted?.call();
  }

  Widget _scrollablePage(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 32).clamp(0.0, double.infinity),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(l10nProvider);
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _complete,
                child: Text(
                  l10n.onboardingSkip,
                  style: TextStyle(
                    color: context.textMuted,
                    fontSize: 15,
                  ),
                ),
              ),
            ),

            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _buildLanguagePage(),
                  _buildWelcomePage(),
                  _buildHowItWorksPage(),
                  _buildSetupPage(),
                ],
              ),
            ),

            // Dots + Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: Column(
                children: [
                  // Page dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final active = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          gradient: active ? AppColors.focusGradient : null,
                          color: active ? null : context.card,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 28),

                  // Next/Complete button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: _nextPage,
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        _currentPage == 3
                            ? l10n.onboardingStart
                            : l10n.onboardingNext,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  // PAGE 0: LANGUAGE SELECTION
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildLanguagePage() {
    return _scrollablePage(
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🌐', style: TextStyle(fontSize: 80)),
          const SizedBox(height: 32),
          Text(
            'Tilni tanlang\nSelect language\nВыберите язык',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 32),
          _LanguageOption(
            title: 'O\'zbekcha',
            emoji: '🇺🇿',
            selected: _selectedLang == AppLanguage.uz,
            onTap: () {
              setState(() => _selectedLang = AppLanguage.uz);
              ref.read(settingsProvider.notifier).setLanguage(AppLanguage.uz);
            },
          ),
          const SizedBox(height: 12),
          _LanguageOption(
            title: 'Русский',
            emoji: '🇷🇺',
            selected: _selectedLang == AppLanguage.ru,
            onTap: () {
              setState(() => _selectedLang = AppLanguage.ru);
              ref.read(settingsProvider.notifier).setLanguage(AppLanguage.ru);
            },
          ),
          const SizedBox(height: 12),
          _LanguageOption(
            title: 'English',
            emoji: '🇬🇧',
            selected: _selectedLang == AppLanguage.en,
            onTap: () {
              setState(() => _selectedLang = AppLanguage.en);
              ref.read(settingsProvider.notifier).setLanguage(AppLanguage.en);
            },
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  // PAGE 1: WELCOME
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildWelcomePage() {
    final l10n = ref.watch(l10nProvider);
    return _scrollablePage(
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Tomato icon with glow
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.15),
                  Colors.transparent,
                ],
              ),
            ),
            child: const Center(
              child: Text('🍅', style: TextStyle(fontSize: 80)),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            l10n.onboardingWelcomeTitle,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.onboardingWelcomeSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: context.textMuted,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  // PAGE 2: HOW IT WORKS
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildHowItWorksPage() {
    final l10n = ref.watch(l10nProvider);
    return _scrollablePage(
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l10n.onboardingHowItWorks,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 32),
          _StepCard(
            number: '1',
            emoji: '🎯',
            title: l10n.onboardingStep1Title,
            subtitle: l10n.onboardingStep1Desc,
            color: AppColors.focusStart,
          ),
          const SizedBox(height: 12),
          Icon(Icons.arrow_downward_rounded,
              color: context.textMuted, size: 24),
          const SizedBox(height: 12),
          _StepCard(
            number: '2',
            emoji: '☕',
            title: l10n.onboardingStep2Title,
            subtitle: l10n.onboardingStep2Desc,
            color: AppColors.shortBreakStart,
          ),
          const SizedBox(height: 12),
          Icon(Icons.arrow_downward_rounded,
              color: context.textMuted, size: 24),
          const SizedBox(height: 12),
          _StepCard(
            number: '3',
            emoji: '🔄',
            title: l10n.onboardingStep3Title,
            subtitle: l10n.onboardingStep3Desc,
            color: AppColors.longBreakStart,
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════
  // PAGE 3: SETUP
  // ═════════════════════════════════════════════════════════════════════════

  Widget _buildSetupPage() {
    final l10n = ref.watch(l10nProvider);
    return _scrollablePage(
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('👋', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 20),
          Text(
            l10n.onboardingSetupTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 24),

          // Name input
          TextField(
            controller: _nameController,
            style: TextStyle(color: context.textPrimary, fontSize: 16),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: l10n.settingsProfileName,
              prefixIcon:
                  Icon(Icons.person_rounded, color: context.textMuted),
            ),
          ),
          const SizedBox(height: 24),

          // Daily goal
          Text(
            l10n.onboardingSetupGoal,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [4, 6, 8, 10, 12].map((goal) {
              final selected = goal == _selectedGoal;
              return GestureDetector(
                onTap: () => setState(() => _selectedGoal = goal),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: selected ? AppColors.focusGradient : null,
                    color: selected ? null : context.card,
                    borderRadius: BorderRadius.circular(16),
                    border: selected
                        ? null
                        : Border.all(color: context.dividerColor),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color:
                                  AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 16,
                            )
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$goal',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? Colors.white
                                : context.textPrimary,
                          ),
                        ),
                        Text(
                          '🍅',
                          style: TextStyle(fontSize: selected ? 14 : 12),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ── Step Card Widget ──

class _StepCard extends StatelessWidget {
  final String number, emoji, title, subtitle;
  final Color color;

  const _StepCard({
    required this.number,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Language Option Widget ──

class _LanguageOption extends StatelessWidget {
  final String title, emoji;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.title,
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? AppColors.focusStart.withValues(alpha: 0.15) : context.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.focusStart : context.dividerColor,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? AppColors.focusStart : context.textPrimary,
              ),
            ),
            const Spacer(),
            if (selected)
              const Icon(Icons.check_circle_rounded, color: AppColors.focusStart, size: 28),
          ],
        ),
      ),
    );
  }
}
