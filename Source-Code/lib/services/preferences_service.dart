import 'package:shared_preferences/shared_preferences.dart';

import '../models/pet_type.dart';

/// Persisted reminder & notification preferences for PlantSafePet.
class ReminderSettings {
  const ReminderSettings({
    this.remindersEnabled = true,
    this.seasonalAlertsEnabled = true,
    this.weeklyCheckEnabled = false,
  });

  final bool remindersEnabled;
  final bool seasonalAlertsEnabled;
  final bool weeklyCheckEnabled;

  ReminderSettings copyWith({
    bool? remindersEnabled,
    bool? seasonalAlertsEnabled,
    bool? weeklyCheckEnabled,
  }) {
    return ReminderSettings(
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      seasonalAlertsEnabled:
          seasonalAlertsEnabled ?? this.seasonalAlertsEnabled,
      weeklyCheckEnabled: weeklyCheckEnabled ?? this.weeklyCheckEnabled,
    );
  }
}

/// Lightweight offline persistence for PlantSafePet user preferences.
class PreferencesService {
  const PreferencesService();

  static const String selectedPetKey = 'selected_pet_type';
  static const String remindersEnabledKey = 'reminders_enabled';
  static const String seasonalAlertsKey = 'seasonal_alerts_enabled';
  static const String weeklyCheckKey = 'weekly_check_enabled';
  static const String plantNetApiKeyPref = 'plantnet_api_key';

  Future<PetType> loadSelectedPet() async {
    final prefs = await SharedPreferences.getInstance();
    return PetType.fromStorageValue(prefs.getString(selectedPetKey));
  }

  Future<void> saveSelectedPet(PetType petType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedPetKey, petType.storageValue);
  }

  Future<ReminderSettings> loadReminderSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return ReminderSettings(
      remindersEnabled: prefs.getBool(remindersEnabledKey) ?? true,
      seasonalAlertsEnabled: prefs.getBool(seasonalAlertsKey) ?? true,
      weeklyCheckEnabled: prefs.getBool(weeklyCheckKey) ?? false,
    );
  }

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(remindersEnabledKey, settings.remindersEnabled);
    await prefs.setBool(seasonalAlertsKey, settings.seasonalAlertsEnabled);
    await prefs.setBool(weeklyCheckKey, settings.weeklyCheckEnabled);
  }

  Future<String> loadPlantNetApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(plantNetApiKeyPref) ?? '';
  }

  Future<void> savePlantNetApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(plantNetApiKeyPref, apiKey.trim());
  }
}
