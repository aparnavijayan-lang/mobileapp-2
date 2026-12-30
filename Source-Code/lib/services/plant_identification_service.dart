import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Status of a real plant identification API request.
enum PlantIdentificationStatus {
  identified,
  uncertain,
  notConfigured,
  failed,
}

/// Single candidate returned by the plant identification API.
class PlantIdentificationMatch {
  const PlantIdentificationMatch({
    required this.commonName,
    required this.scientificName,
    required this.confidence,
  });

  final String commonName;
  final String scientificName;
  final double confidence; // 0.0 to 1.0
}

/// Result of calling [PlantIdentificationService.identify].
class PlantIdentificationResult {
  const PlantIdentificationResult({
    required this.status,
    this.matches = const [],
    this.message,
  });

  final PlantIdentificationStatus status;
  final List<PlantIdentificationMatch> matches;
  final String? message;

  PlantIdentificationMatch? get topMatch =>
      matches.isEmpty ? null : matches.first;
}

/// Integrates the Pl@ntNet Identify API v2 (`my-api.plantnet.org`).
/// Never fabricates identification results when unconfigured or offline.
class PlantIdentificationService {
  PlantIdentificationService({
    http.Client? client,
    String? apiKey,
  })  : _client = client ?? http.Client(),
        _overrideApiKey = apiKey;

  static const String envApiKey = String.fromEnvironment('PLANTNET_API_KEY');
  static const double minimumConfidence = 0.15;

  final http.Client _client;
  final String? _overrideApiKey;

  String get _effectiveApiKey {
    final override = _overrideApiKey?.trim() ?? '';
    if (override.isNotEmpty) return override;
    return envApiKey.trim();
  }

  bool get isConfigured => _effectiveApiKey.isNotEmpty;

  Future<PlantIdentificationResult> identify({
    required Uint8List imageBytes,
    required String filename,
    String? savedApiKey,
  }) async {
    final apiKey = (savedApiKey?.trim().isNotEmpty ?? false)
        ? savedApiKey!.trim()
        : _effectiveApiKey;

    if (apiKey.isEmpty) {
      return const PlantIdentificationResult(
        status: .notConfigured,
        message:
            'Plant identification API key is not configured. Add your Pl@ntNet API key in Settings or pass --dart-define=PLANTNET_API_KEY=YOUR_KEY.',
      );
    }

    if (imageBytes.isEmpty) {
      return const PlantIdentificationResult(
        status: .failed,
        message: 'The selected image is empty or invalid.',
      );
    }

    try {
      final uri = Uri.https(
        'my-api.plantnet.org',
        '/v2/identify/all',
        {'api-key': apiKey, 'nb-results': '3'},
      );

      final request = http.MultipartRequest('POST', uri)
        ..fields['organs'] = 'auto'
        ..files.add(
          http.MultipartFile.fromBytes(
            'images',
            imageBytes,
            filename: filename.isEmpty ? 'plant.jpg' : filename,
          ),
        );

      final streamed = await _client.send(request);
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode != 200) {
        return PlantIdentificationResult(
          status: .failed,
          message:
              'Identification service returned HTTP ${response.statusCode}. Please try again or search manually.',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final rawResults = (decoded['results'] as List<dynamic>?) ?? const [];

      final matches = <PlantIdentificationMatch>[];
      for (final item in rawResults) {
        final map = item as Map<String, dynamic>;
        final score = (map['score'] as num?)?.toDouble() ?? 0.0;
        final species = (map['species'] as Map<String, dynamic>?) ?? const {};
        final scientificName =
            (species['scientificNameWithoutAuthor'] as String?) ??
                (species['scientificName'] as String?) ??
                '';
        final commonNames =
            ((species['commonNames'] as List<dynamic>?) ?? const [])
                .map((e) => e.toString())
                .toList(growable: false);

        if (scientificName.isEmpty) continue;
        matches.add(
          PlantIdentificationMatch(
            commonName:
                commonNames.isNotEmpty ? commonNames.first : scientificName,
            scientificName: scientificName,
            confidence: score,
          ),
        );
      }

      if (matches.isEmpty || matches.first.confidence < minimumConfidence) {
        return PlantIdentificationResult(
          status: .uncertain,
          matches: matches,
          message:
              'Could not confidently identify this plant. Try a clearer photo or search by name.',
        );
      }

      return PlantIdentificationResult(
        status: .identified,
        matches: matches,
      );
    } catch (_) {
      return const PlantIdentificationResult(
        status: .failed,
        message:
            'Unable to reach the plant identification service. Check your connection or search manually.',
      );
    }
  }
}
