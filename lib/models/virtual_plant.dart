import '../core/l10n.dart';

class VirtualPlant {
  final String id;
  final String name;
  final String emoji;
  final int price;
  final int requiredStreak;
  final int requiredLevel;

  const VirtualPlant({
    required this.id,
    required this.name,
    required this.emoji,
    this.price = 0,
    this.requiredStreak = 0,
    this.requiredLevel = 1,
  });

  String localizedName(AppLocalizations l10n) {
    switch (id) {
      case 'plant_1':
        return l10n.plantSeed;
      case 'plant_2':
        return l10n.plantSprout;
      case 'plant_3':
        return l10n.plantDaisy;
      case 'plant_4':
        return l10n.plantCactus;
      case 'plant_5':
        return l10n.plantRose;
      case 'plant_6':
        return l10n.plantPine;
      case 'plant_7':
        return l10n.plantOak;
      case 'plant_8':
        return l10n.plantGoldenTree;
      default:
        return name;
    }
  }
}

const List<VirtualPlant> allVirtualPlants = [
  VirtualPlant(id: 'plant_1', name: "Urug'", emoji: '🌰', price: 0, requiredLevel: 1),
  VirtualPlant(id: 'plant_2', name: 'Nihol', emoji: '🌱', price: 50, requiredLevel: 2),
  VirtualPlant(id: 'plant_3', name: 'Moychechak', emoji: '🌼', price: 100, requiredLevel: 3),
  VirtualPlant(id: 'plant_4', name: 'Kaktus', emoji: '🌵', price: 200, requiredLevel: 4),
  VirtualPlant(id: 'plant_5', name: 'Atirgul', emoji: '🌹', price: 300, requiredLevel: 5, requiredStreak: 3),
  VirtualPlant(id: 'plant_6', name: "Qarag'ay", emoji: '🌲', price: 500, requiredLevel: 6, requiredStreak: 7),
  VirtualPlant(id: 'plant_7', name: 'Eman', emoji: '🌳', price: 1000, requiredLevel: 8, requiredStreak: 14),
  VirtualPlant(id: 'plant_8', name: 'Oltin daraxt', emoji: '✨', price: 2000, requiredLevel: 10, requiredStreak: 30),
];
