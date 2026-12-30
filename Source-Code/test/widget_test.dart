import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:plant_safe_pet/main.dart';
import 'package:plant_safe_pet/models/history_entry.dart';
import 'package:plant_safe_pet/models/pet_type.dart';
import 'package:plant_safe_pet/screens/scan_screen.dart';
import 'package:plant_safe_pet/services/favorites_service.dart';
import 'package:plant_safe_pet/services/history_service.dart';
import 'package:plant_safe_pet/services/image_picker_service.dart';
import 'package:plant_safe_pet/services/plant_database.dart';
import 'package:plant_safe_pet/services/plant_identification_service.dart';
import 'package:plant_safe_pet/services/preferences_service.dart';
import 'package:plant_safe_pet/services/toxicity_checker.dart';
import 'package:plant_safe_pet/theme/app_colors.dart';
import 'package:plant_safe_pet/theme/app_styles.dart';
import 'package:plant_safe_pet/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PlantDatabase loads offline plants.json and filters by query and pet', () async {
    final db = PlantDatabase();
    final all = await db.load();

    expect(all.length, greaterThanOrEqualTo(30));
    expect(
      all.any((p) => p.scientificName == 'Lilium longiflorum'),
      isTrue,
    );

    final lilyForCats = await db.search(
      'Lilium',
      pet: PetType.cats,
      safetyFilter: SafetyLevel.toxic,
    );
    expect(lilyForCats.length, 1);
    expect(lilyForCats.first.commonName, 'Easter Lily');

    final safeForBirds = await db.search(
      '',
      pet: PetType.birds,
      safetyFilter: SafetyLevel.safe,
    );
    expect(safeForBirds.any((p) => p.commonName == 'Spider Plant'), isTrue);

    final alternatives = await db.safeAlternativesFor(
      PetType.cats,
      excludePlantId: 'easter-lily',
    );
    expect(alternatives, isNotEmpty);
    expect(
      alternatives.every((p) => p.levelFor(PetType.cats) == SafetyLevel.safe),
      isTrue,
    );
  });

  test('ToxicityChecker checks Dogs, Cats, and Birds separately and returns Unknown for missing plants', () async {
    final checker = ToxicityChecker();

    final lily = await checker.checkByName('Easter Lily');
    expect(lily.plant?.commonName, 'Easter Lily');
    expect(lily.statusFor(PetType.cats), SafetyLevel.toxic);
    expect(lily.statusFor(PetType.birds), SafetyLevel.toxic);
    expect(lily.statusFor(PetType.dogs), SafetyLevel.caution);

    final unknown = await checker.checkByName('Nonexistent Mystery Plant');
    expect(unknown.plant, isNull);
    expect(unknown.statusFor(PetType.dogs), SafetyLevel.unknown);
    expect(unknown.statusFor(PetType.cats), SafetyLevel.unknown);
    expect(unknown.statusFor(PetType.birds), SafetyLevel.unknown);
  });

  test('HistoryService saves and loads search and scan entries locally', () async {
    const historyService = HistoryService();
    await historyService.addEntry(
      HistoryEntry(
        plantName: 'Easter Lily',
        scientificName: 'Lilium longiflorum',
        petType: PetType.cats,
        safetyLevel: SafetyLevel.toxic,
        source: 'scan',
        timestamp: DateTime(2026, 12, 30),
      ),
    );

    final loaded = await historyService.loadHistory();
    expect(loaded.length, 1);
    expect(loaded.first.plantName, 'Easter Lily');
    expect(loaded.first.safetyLevel, SafetyLevel.toxic);
    expect(loaded.first.source, 'scan');
  });

  test('FavoritesService saves and toggles favorite plant IDs', () async {
    const favoritesService = FavoritesService();
    final added = await favoritesService.toggleFavorite('spider-plant');
    expect(added.contains('spider-plant'), isTrue);

    final loaded = await favoritesService.loadFavoriteIds();
    expect(loaded.contains('spider-plant'), isTrue);

    final removed = await favoritesService.toggleFavorite('spider-plant');
    expect(removed.contains('spider-plant'), isFalse);
  });

  test('PreferencesService saves and loads ReminderSettings', () async {
    const prefsService = PreferencesService();
    await prefsService.saveReminderSettings(
      const ReminderSettings(
        remindersEnabled: false,
        seasonalAlertsEnabled: false,
        weeklyCheckEnabled: true,
      ),
    );

    final loaded = await prefsService.loadReminderSettings();
    expect(loaded.remindersEnabled, isFalse);
    expect(loaded.seasonalAlertsEnabled, isFalse);
    expect(loaded.weeklyCheckEnabled, isTrue);
  });

  testWidgets('Home dashboard supports Dogs, Cats, and Birds selection and persists state', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PlantSafePetApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to PlantSafePet'), findsOneWidget);
    expect(find.text('Who are we protecting?'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Dogs'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Cats'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Birds'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Birds'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('selected_pet_type'), 'birds');

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Bird safety note'), findsOneWidget);

    await tester.tap(find.text('Search'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('plants for Birds'), findsOneWidget);
    expect(find.text('Spider Plant'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Lilium');
    await tester.pumpAndSettle();
    expect(find.text('Easter Lily'), findsWidgets);
    expect(find.text('Spider Plant'), findsNothing);

    await tester.tap(find.text('Easter Lily').last);
    await tester.pumpAndSettle();
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Identification details'), findsOneWidget);
    expect(find.text('Safety by pet'), findsOneWidget);
    expect(find.text('Dangerous plant parts'), findsOneWidget);
    expect(find.text('Flowers'), findsOneWidget);
    expect(find.text('Possible symptoms by pet'), findsOneWidget);
    expect(find.text('Lilium longiflorum'), findsOneWidget);
  });

  testWidgets('Selected pet restores from SharedPreferences on restart', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'selected_pet_type': 'cats'});

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PlantSafePetApp());
    await tester.pumpAndSettle();

    final catsChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Cats'),
    );
    expect(catsChip.selected, isTrue);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Cat safety note'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches between all four screens on mobile', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PlantSafePetApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('PlantSafePet'), findsOneWidget);

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Scan Plant'), findsOneWidget);
    expect(find.text('Identify a plant'), findsOneWidget);

    await tester.tap(find.text('Search'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Search Plants'), findsOneWidget);
    expect(find.text('Spider Plant'), findsOneWidget);

    await tester.tap(find.text('Emergency'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Emergency Help'), findsOneWidget);
    expect(find.text('Act quickly'), findsOneWidget);
    expect(find.text('Check suspected plant'), findsOneWidget);
    expect(find.text('Immediate steps'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Veterinary contact guidance'), findsOneWidget);
  });

  testWidgets('Wide layout switches to NavigationRail', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PlantSafePetApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  test('AppTheme configures matching light and dark green-and-white schemes', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.light.colorScheme.primary, AppColors.primary);
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.lightBackground);

    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.dark.colorScheme.primary, AppColors.primaryLight);
    expect(AppTheme.dark.scaffoldBackgroundColor, AppColors.darkBackground);
  });

  testWidgets('ScanScreen supports camera and gallery image selection', (
    WidgetTester tester,
  ) async {
    final fakePicker = _FakePlantImagePickerService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ScanScreen(imagePickerService: fakePicker),
        ),
      ),
    );

    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);

    await tester.tap(find.text('Take photo'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('camera_leaf.png'), findsOneWidget);
    expect(find.text('Retake photo'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Identify a plant'), findsOneWidget);

    await tester.tap(find.text('Choose from gallery'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('gallery_lily.png'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Easter Lily');
    await tester.tap(find.text('Check'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Easter Lily'), findsWidgets);
    expect(find.text('Cats: Toxic'), findsOneWidget);
    expect(find.text('Pet-safe alternatives for Dogs'), findsOneWidget);
    expect(find.text('View full details'), findsOneWidget);
  });

  test('PetType.fromStorageValue resolves all pets and defaults to dogs', () {
    expect(PetType.fromStorageValue('dogs'), PetType.dogs);
    expect(PetType.fromStorageValue('cats'), PetType.cats);
    expect(PetType.fromStorageValue('birds'), PetType.birds);
    expect(PetType.fromStorageValue('invalid'), PetType.dogs);
    expect(PetType.fromStorageValue(null), PetType.dogs);
  });

  test('PlantDatabase.search matches aliases and symptoms', () async {
    final db = PlantDatabase();
    final byAlias = await db.search("Devil's Ivy", pet: PetType.dogs);
    expect(byAlias.length, 1);
    expect(byAlias.first.commonName, 'Pothos');

    final bySymptom = await db.search('kidney failure', pet: PetType.cats);
    expect(bySymptom.any((p) => p.commonName == 'Easter Lily'), isTrue);
  });

  testWidgets('ScanScreen displays Unknown status for unrecognized plant', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: ScanScreen(selectedPet: PetType.birds),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Mystery Fern X');
    await tester.tap(find.text('Check'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unknown plant'), findsOneWidget);
    expect(find.text('Birds: Unknown'), findsOneWidget);
    expect(find.text('Pet-safe alternatives for Birds'), findsOneWidget);
  });

  test('PlantIdentificationService handles unconfigured, success, and error responses', () async {
    final unconfigured = PlantIdentificationService(apiKey: '');
    final noKeyResult = await unconfigured.identify(
      imageBytes: Uint8List.fromList([1, 2, 3]),
      filename: 'leaf.jpg',
    );
    expect(noKeyResult.status, PlantIdentificationStatus.notConfigured);

    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'results': [
            {
              'score': 0.87,
              'species': {
                'scientificNameWithoutAuthor': 'Lilium longiflorum',
                'commonNames': ['Easter Lily'],
              },
            },
          ],
        }),
        200,
      );
    });

    final configured = PlantIdentificationService(
      client: mockClient,
      apiKey: 'test-key',
    );
    final okResult = await configured.identify(
      imageBytes: Uint8List.fromList([1, 2, 3]),
      filename: 'lily.jpg',
    );
    expect(okResult.status, PlantIdentificationStatus.identified);
    expect(okResult.topMatch?.commonName, 'Easter Lily');
    expect(okResult.topMatch?.confidence, 0.87);

    final errorClient = MockClient((_) async => http.Response('error', 500));
    final errService = PlantIdentificationService(
      client: errorClient,
      apiKey: 'test-key',
    );
    final errResult = await errService.identify(
      imageBytes: Uint8List.fromList([1, 2, 3]),
      filename: 'lily.jpg',
    );
    expect(errResult.status, PlantIdentificationStatus.failed);
  });
}

class _FakePlantImagePickerService extends PlantImagePickerService {
  static final _samplePng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  );

  @override
  Future<PickedPlantImage?> pickFromCamera() async {
    return PickedPlantImage(name: 'camera_leaf.png', bytes: _samplePng);
  }

  @override
  Future<PickedPlantImage?> pickFromGallery() async {
    return PickedPlantImage(name: 'gallery_lily.png', bytes: _samplePng);
  }
}
