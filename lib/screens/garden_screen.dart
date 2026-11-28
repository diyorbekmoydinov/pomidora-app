import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../core/l10n.dart';
import '../models/virtual_plant.dart';
import '../providers/profile_provider.dart';

class GardenScreen extends ConsumerWidget {
  const GardenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final notifier = ref.read(profileProvider.notifier);
    final l10n = ref.watch(l10nProvider);

    return SafeArea(
      child: Scaffold(
        backgroundColor: context.bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            l10n.gardenTitle,
            style: TextStyle(
              color: context.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.monetization_on, color: AppColors.warning, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '${profile.coins}',
                    style: const TextStyle(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Text('🌿', style: TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.gardenWhatIsThis,
                          style: TextStyle(
                            color: context.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.gardenDesc,
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: allVirtualPlants.length,
                itemBuilder: (context, index) {
                  final plant = allVirtualPlants[index];
                  final isOwned = profile.ownedPlants.contains(plant.id);
                  final isSelected = profile.selectedPlantId == plant.id;
                  final userLevel = ref.read(profileProvider.notifier).currentLevel.level;
                  final isLevelLocked = userLevel < plant.requiredLevel;
                  final canBuy = !isLevelLocked &&
                      profile.coins >= plant.price &&
                      profile.effectiveStreak >= plant.requiredStreak;

                  return _PlantCard(
                    plant: plant,
                    isOwned: isOwned,
                    isSelected: isSelected,
                    canBuy: canBuy,
                    isLevelLocked: isLevelLocked,
                    l10n: l10n,
                    onTap: () {
                      if (isOwned) {
                        notifier.selectPlant(plant.id);
                      } else if (isLevelLocked) {
                        _showLevelLockedDialog(context, plant, l10n);
                      } else if (canBuy) {
                        _showBuyDialog(context, plant, notifier, l10n);
                      } else {
                        _showCannotBuyDialog(context, plant, l10n);
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBuyDialog(BuildContext context, VirtualPlant plant, ProfileNotifier notifier, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.card,
        title: Text(l10n.gardenBuy, style: TextStyle(color: ctx.textPrimary)),
        content: Text(
          '${plant.emoji} ${l10n.gardenBuyConfirm(plant.localizedName(l10n), plant.price)}',
          style: TextStyle(color: ctx.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              notifier.buyPlant(plant.id);
              Navigator.pop(ctx);
            },
            child: Text(l10n.gardenBuy),
          ),
        ],
      ),
    );
  }

  void _showCannotBuyDialog(BuildContext context, VirtualPlant plant, AppLocalizations l10n) {
    final desc = plant.requiredStreak > 0
        ? l10n.gardenNotEnoughCoinsDesc(plant.price, plant.requiredStreak)
        : switch (l10n.lang) {
            AppLanguage.uz =>
              'Bu o\'simlikni ochish uchun sizga ${plant.price} tanga kerak.',
            AppLanguage.ru =>
              'Для открытия этого растения нужно ${plant.price} монет.',
            AppLanguage.en =>
              'You need ${plant.price} coins to unlock this plant.',
          };
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.card,
        title: Text(l10n.gardenNotEnoughCoins, style: TextStyle(color: ctx.textPrimary)),
        content: Text(
          desc,
          style: TextStyle(color: ctx.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  void _showLevelLockedDialog(BuildContext context, VirtualPlant plant, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.card,
        title: Text(l10n.gardenLevelLocked, style: TextStyle(color: ctx.textPrimary)),
        content: Text(
          l10n.gardenLevelLockedDesc(plant.requiredLevel),
          style: TextStyle(color: ctx.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}

class _PlantCard extends StatelessWidget {
  final VirtualPlant plant;
  final bool isOwned;
  final bool isSelected;
  final bool canBuy;
  final bool isLevelLocked;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  const _PlantCard({
    required this.plant,
    required this.isOwned,
    required this.isSelected,
    required this.canBuy,
    required this.isLevelLocked,
    required this.l10n,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected 
        ? AppColors.success 
        : (isOwned ? context.dividerColor : Colors.transparent);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(plant.emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(
              plant.localizedName(l10n),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isOwned ? context.textPrimary : context.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            if (isSelected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.gardenSelected,
                  style: const TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              )
            else if (isOwned)
              Text(l10n.gardenOwned, style: const TextStyle(color: Colors.grey, fontSize: 12))
            else if (isLevelLocked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('Lv. ${plant.requiredLevel}', style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(canBuy ? Icons.lock_open : Icons.lock,
                      size: 14, color: canBuy ? AppColors.warning : Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    plant.requiredStreak > 0
                        ? '${plant.price} · 🔥${plant.requiredStreak}'
                        : '${plant.price}',
                    style: TextStyle(
                      color: canBuy ? AppColors.warning : Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
