import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/sound_service.dart';
import '../providers/settings_provider.dart';

class MusicScreen extends ConsumerStatefulWidget {
  const MusicScreen({super.key});

  @override
  ConsumerState<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends ConsumerState<MusicScreen>
    with SingleTickerProviderStateMixin {
  late double _volume;
  late AnimationController _spinController;
  late Animation<double> _spinAnimation;
  bool _isPlaying = false;

  // Foydalanuvchiga Lo-Fi birinchi bo'lib ko'rinadigan chiroyli tartib
  static const List<AmbientSound> _displayOrder = [
    AmbientSound.lofi,
    AmbientSound.rain,
    AmbientSound.forest,
    AmbientSound.cafe,
    AmbientSound.whiteNoise,
    AmbientSound.none,
  ];

  @override
  void initState() {
    super.initState();
    _volume = ref.read(settingsProvider).ambientVolume;
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _spinAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_spinController);
    _isPlaying = SoundService.isAmbientPlaying &&
        ref.read(settingsProvider).ambientSound != AmbientSound.none;
    if (_isPlaying) {
      _spinController.repeat();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  List<Color> _gradientForSound(AmbientSound sound) {
    switch (sound) {
      case AmbientSound.lofi:
        return [const Color(0xFF3A1C71), const Color(0xFFD76D77)];
      case AmbientSound.rain:
        return [const Color(0xFF1A3A5C), const Color(0xFF2E6BA8)];
      case AmbientSound.forest:
        return [const Color(0xFF1A3A1A), const Color(0xFF2E7D32)];
      case AmbientSound.cafe:
        return [const Color(0xFF3E2723), const Color(0xFF795548)];
      case AmbientSound.whiteNoise:
        return [const Color(0xFF2C2C2C), const Color(0xFF616161)];
      case AmbientSound.none:
        return [const Color(0xFF1A1A2E), const Color(0xFF16213E)];
    }
  }

  void _onSoundTap(AmbientSound sound, AmbientSound currentSound) {
    AppHaptics.medium();
    if (sound == AmbientSound.none || (currentSound == sound && _isPlaying)) {
      SoundService.stopAmbient();
      ref.read(settingsProvider.notifier).setAmbientSound(AmbientSound.none);
      _spinController.stop();
      setState(() => _isPlaying = false);
    } else {
      SoundService.playAmbient(sound, volume: _volume);
      ref.read(settingsProvider.notifier).setAmbientSound(sound);
      if (!_spinController.isAnimating) {
        _spinController.repeat();
      }
      setState(() => _isPlaying = true);
    }
  }

  Widget _buildSoundCard(
    AmbientSound sound,
    AmbientSound currentSound,
    AppLocalizations l10n,
  ) {
    final isSelected = currentSound == sound;
    final isPlayingCard = isSelected && _isPlaying && sound != AmbientSound.none;
    final gradientColors = _gradientForSound(sound);

    return GestureDetector(
      onTap: () => _onSoundTap(sound, currentSound),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? gradientColors
                : [
                    context.card,
                    context.cardElevated,
                  ],
          ),
          border: isSelected
              ? Border.all(
                  color: AppColors.primary,
                  width: 2.2,
                )
              : Border.all(
                  color: context.dividerColor,
                  width: 1,
                ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isPlayingCard)
                RotationTransition(
                  turns: _spinAnimation,
                  child: Text(
                    sound.emoji,
                    style: const TextStyle(fontSize: 48),
                  ),
                )
              else
                Text(
                  sound.emoji,
                  style: const TextStyle(fontSize: 48),
                ),
              const SizedBox(height: 8),
              Text(
                sound.getLabel(l10n),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? Colors.white : context.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isPlayingCard
                    ? const Icon(
                        Icons.pause_circle_filled_rounded,
                        key: ValueKey('playing'),
                        color: Colors.white,
                        size: 24,
                      )
                    : isSelected && sound == AmbientSound.none
                        ? const Icon(
                            Icons.volume_off_rounded,
                            key: ValueKey('muted_active'),
                            color: Colors.white,
                            size: 24,
                          )
                        : Icon(
                            sound == AmbientSound.none
                                ? Icons.volume_off_outlined
                                : Icons.play_circle_outline_rounded,
                            key: const ValueKey('idle'),
                            color: isSelected ? Colors.white : context.textMuted,
                            size: 22,
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVolumeSlider(AppLocalizations l10n) {
    final percent = (_volume * 100).round();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.volume_up_rounded,
                  color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Text(
                l10n.musicVolume,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: context.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$percent%',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.primary.withValues(alpha: 0.2),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.15),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
              trackHeight: 4,
            ),
            child: Slider(
              value: _volume,
              min: 0.0,
              max: 1.0,
              onChanged: (val) {
                setState(() {
                  _volume = val;
                });
                SoundService.setAmbientVolume(val);
              },
              onChangeEnd: (val) {
                AppHaptics.light();
                ref.read(settingsProvider.notifier).setAmbientVolume(val);
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0%',
                  style: TextStyle(fontSize: 11, color: context.textMuted)),
              Text('100%',
                  style: TextStyle(fontSize: 11, color: context.textMuted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(AppLocalizations l10n) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.12),
            AppColors.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.musicTip,
              style: TextStyle(
                fontSize: 13,
                color: context.textPrimary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(l10nProvider);
    final settings = ref.watch(settingsProvider);
    final currentSound = settings.ambientSound;
    final activelyPlaying = _isPlaying && currentSound != AmbientSound.none;

    if (!activelyPlaying && _spinController.isAnimating) {
      _spinController.stop();
    }

    return Scaffold(
      backgroundColor: context.bg,
      appBar: Navigator.canPop(context)
          ? AppBar(
              backgroundColor: context.bg,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              title: Text(
                l10n.musicTitle,
                style: TextStyle(
                  color: context.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              centerTitle: true,
            )
          : null,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    20, Navigator.canPop(context) ? 8 : 24, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!Navigator.canPop(context)) ...[
                      Text(
                        l10n.musicTitle,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      l10n.musicSubtitle,
                      style: TextStyle(
                        fontSize: 15,
                        color: context.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (activelyPlaying)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.graphic_eq_rounded,
                                color: AppColors.primary, size: 16),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '${l10n.musicNowPlaying}: ${currentSound.emoji} ${currentSound.getLabel(l10n)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final sound = _displayOrder[index];
                    return _buildSoundCard(sound, currentSound, l10n);
                  },
                  childCount: _displayOrder.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.92,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: _buildVolumeSlider(l10n),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                child: _buildInfoCard(l10n),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
