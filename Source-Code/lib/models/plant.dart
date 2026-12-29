import '../theme/app_styles.dart';
import 'pet_type.dart';

/// Offline plant entry with scientific name, description, identification traits,
/// and per-pet toxicity details.
class Plant {
  const Plant({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.aliases,
    required this.description,
    required this.identificationTips,
    required this.toxicityByPet,
    required this.toxicPrinciples,
    required this.dangerousParts,
    required this.symptoms,
    required this.symptomsByPet,
    required this.notes,
  });

  final String id;
  final String commonName;
  final String scientificName;
  final List<String> aliases;
  final String description;
  final String identificationTips;
  final Map<PetType, SafetyLevel> toxicityByPet;
  final String toxicPrinciples;
  final List<String> dangerousParts;
  final String symptoms;
  final Map<PetType, String> symptomsByPet;
  final String notes;

  SafetyLevel levelFor(PetType pet) {
    return toxicityByPet[pet] ?? SafetyLevel.unknown;
  }

  String symptomsFor(PetType pet) {
    final specific = symptomsByPet[pet];
    if (specific != null && specific.isNotEmpty) return specific;
    return symptoms;
  }

  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;

    return commonName.toLowerCase().contains(normalized) ||
        scientificName.toLowerCase().contains(normalized) ||
        symptoms.toLowerCase().contains(normalized) ||
        aliases.any((alias) => alias.toLowerCase().contains(normalized));
  }

  factory Plant.fromJson(Map<String, dynamic> json) {
    final rawToxicity = (json['toxicity'] as Map<String, dynamic>?) ?? const {};
    final toxicityMap = <PetType, SafetyLevel>{
      for (final pet in PetType.values)
        pet: _parseSafetyLevel(rawToxicity[pet.storageValue] as String?),
    };

    final notes = json['notes'] as String? ?? '';
    final defaultSymptoms = json['symptoms'] as String? ?? '';
    final rawSymptomsByPet =
        (json['symptomsByPet'] as Map<String, dynamic>?) ?? const {};
    final symptomsMap = <PetType, String>{
      for (final pet in PetType.values)
        pet: (rawSymptomsByPet[pet.storageValue] as String?) ?? defaultSymptoms,
    };

    return Plant(
      id: json['id'] as String? ?? '',
      commonName: json['commonName'] as String? ?? '',
      scientificName: json['scientificName'] as String? ?? '',
      aliases: ((json['aliases'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      description: json['description'] as String? ?? notes,
      identificationTips: json['identificationTips'] as String? ??
          'Check leaf shape, stem pattern, and flowers to confirm species.',
      toxicityByPet: toxicityMap,
      toxicPrinciples: json['toxicPrinciples'] as String? ?? 'Unknown',
      dangerousParts: ((json['dangerousParts'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toList(growable: false),
      symptoms: defaultSymptoms,
      symptomsByPet: symptomsMap,
      notes: notes,
    );
  }

  static SafetyLevel _parseSafetyLevel(String? raw) {
    return switch (raw?.toLowerCase()) {
      'safe' => SafetyLevel.safe,
      'toxic' => SafetyLevel.toxic,
      'caution' => SafetyLevel.caution,
      _ => SafetyLevel.unknown,
    };
  }
}
