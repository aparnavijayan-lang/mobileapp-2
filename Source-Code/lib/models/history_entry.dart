import '../theme/app_styles.dart';
import 'pet_type.dart';

/// Locally persisted record of a plant search or scan check.
class HistoryEntry {
  const HistoryEntry({
    required this.plantName,
    required this.scientificName,
    required this.petType,
    required this.safetyLevel,
    required this.source,
    required this.timestamp,
  });

  final String plantName;
  final String scientificName;
  final PetType petType;
  final SafetyLevel safetyLevel;
  final String source; // 'scan' or 'search'
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'plantName': plantName,
        'scientificName': scientificName,
        'petType': petType.storageValue,
        'safetyLevel': safetyLevel.name,
        'source': source,
        'timestamp': timestamp.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    final rawLevel = (json['safetyLevel'] as String?) ?? 'unknown';
    final level = SafetyLevel.values.firstWhere(
      (l) => l.name == rawLevel,
      orElse: () => SafetyLevel.unknown,
    );

    return HistoryEntry(
      plantName: json['plantName'] as String? ?? 'Unknown plant',
      scientificName: json['scientificName'] as String? ?? '',
      petType: PetType.fromStorageValue(json['petType'] as String?),
      safetyLevel: level,
      source: json['source'] as String? ?? 'search',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
