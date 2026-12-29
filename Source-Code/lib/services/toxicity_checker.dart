import '../models/pet_type.dart';
import '../models/plant.dart';
import '../theme/app_styles.dart';
import 'plant_database.dart';

/// Per-pet toxicity check result for a plant query.
class ToxicityCheckResult {
  const ToxicityCheckResult({
    required this.plant,
    required this.statusByPet,
  });

  final Plant? plant;
  final Map<PetType, SafetyLevel> statusByPet;

  SafetyLevel statusFor(PetType pet) {
    return statusByPet[pet] ?? SafetyLevel.unknown;
  }
}

/// Checks plant safety separately for Dogs, Cats, and Birds,
/// returning Safe, Toxic, or Unknown status.
class ToxicityChecker {
  ToxicityChecker({PlantDatabase? database})
      : _database = database ?? PlantDatabase();

  final PlantDatabase _database;

  Future<ToxicityCheckResult> checkByName(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _unknownResult();
    }

    final plants = await _database.load();
    final match = plants.cast<Plant?>().firstWhere(
          (p) =>
              p!.commonName.toLowerCase() == normalized ||
              p.scientificName.toLowerCase() == normalized ||
              p.aliases.any((a) => a.toLowerCase() == normalized),
          orElse: () => plants.cast<Plant?>().firstWhere(
                (p) => p!.matchesQuery(normalized),
                orElse: () => null,
              ),
        );

    if (match == null) {
      return _unknownResult();
    }

    return ToxicityCheckResult(
      plant: match,
      statusByPet: {
        for (final pet in PetType.values) pet: match.levelFor(pet),
      },
    );
  }

  ToxicityCheckResult _unknownResult() {
    return ToxicityCheckResult(
      plant: null,
      statusByPet: {
        for (final pet in PetType.values) pet: SafetyLevel.unknown,
      },
    );
  }
}
