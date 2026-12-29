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
    required this.symptoms,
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
  final String symptoms;
  final String notes;

  SafetyLevel levelFor(PetType pet) {
    return toxicityByPet[pet] ?? SafetyLevel.unknown;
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
      symptoms: json['symptoms'] as String? ?? '',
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
