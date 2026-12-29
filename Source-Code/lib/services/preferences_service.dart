import 'package:shared_preferences/shared_preferences.dart';

import '../models/pet_type.dart';

/// Lightweight offline persistence for PlantSafePet user preferences.
class PreferencesService {
  const PreferencesService();

  static const String selectedPetKey = 'selected_pet_type';

  Future<PetType> loadSelectedPet() async {
    final prefs = await SharedPreferences.getInstance();
    return PetType.fromStorageValue(prefs.getString(selectedPetKey));
  }

  Future<void> saveSelectedPet(PetType petType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedPetKey, petType.storageValue);
  }
}
