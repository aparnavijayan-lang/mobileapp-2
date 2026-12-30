import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/pet_type.dart';
import '../models/plant.dart';
import '../theme/app_styles.dart';

/// Offline-first plant database backed by bundled `assets/data/plants.json`.
class PlantDatabase {
  PlantDatabase({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const String assetPath = 'assets/data/plants.json';

  final AssetBundle _bundle;
  List<Plant>? _cachedPlants;

  Future<List<Plant>> load() async {
    if (_cachedPlants != null) return _cachedPlants!;

    final rawJson = await _bundle.loadString(assetPath);
    final decoded = jsonDecode(rawJson) as List<dynamic>;
    _cachedPlants = decoded
        .map((item) => Plant.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    return _cachedPlants!;
  }

  Future<List<Plant>> search(
    String query, {
    required PetType pet,
    SafetyLevel? safetyFilter,
  }) async {
    final plants = await load();
    return plants.where((plant) {
      if (!plant.matchesQuery(query)) return false;
      if (safetyFilter != null && plant.levelFor(pet) != safetyFilter) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  /// Returns up to [limit] plants marked [SafetyLevel.safe] for [pet].
  Future<List<Plant>> safeAlternativesFor(
    PetType pet, {
    String? excludePlantId,
    int limit = 4,
  }) async {
    final plants = await load();
    return plants
        .where(
          (plant) =>
              plant.id != excludePlantId &&
              plant.levelFor(pet) == SafetyLevel.safe,
        )
        .take(limit)
        .toList(growable: false);
  }
}
