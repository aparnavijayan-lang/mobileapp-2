import 'package:material_ui/material_ui.dart';

/// Pet profiles supported by PlantSafePet filtering and safety tips.
enum PetType {
  dogs(
    storageValue: 'dogs',
    label: 'Dogs',
    icon: Icons.pets_rounded,
    subtitle: 'Checking plant safety tailored for curious pups.',
    tipTitle: 'Dog safety note',
    tipBody:
        'Watch out for sago palm, aloe vera, and azaleas—even small bites can cause stomach upset or severe toxicity.',
  ),
  cats(
    storageValue: 'cats',
    label: 'Cats',
    icon: Icons.cruelty_free_rounded,
    subtitle: 'Checking plant safety tailored for indoor and outdoor cats.',
    tipTitle: 'Cat safety note',
    tipBody:
        'True lilies (even pollen on fur) are extremely dangerous to cats. Keep bouquets and cut stems well out of reach.',
  ),
  birds(
    storageValue: 'birds',
    label: 'Birds',
    icon: Icons.flutter_dash_rounded,
    subtitle: 'Checking plant safety tailored for companion birds.',
    tipTitle: 'Bird safety note',
    tipBody:
        'Keep philodendrons, pothos, and avocado away from cages and perches—birds often chew leaves and stems while exploring.',
  );

  const PetType({
    required this.storageValue,
    required this.label,
    required this.icon,
    required this.subtitle,
    required this.tipTitle,
    required this.tipBody,
  });

  final String storageValue;
  final String label;
  final IconData icon;
  final String subtitle;
  final String tipTitle;
  final String tipBody;

  static PetType fromStorageValue(String? value) {
    return PetType.values.firstWhere(
      (type) => type.storageValue == value,
      orElse: () => PetType.dogs,
    );
  }
}
