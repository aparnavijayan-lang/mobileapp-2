import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:plant_safe_pet/main.dart';
import 'package:plant_safe_pet/theme/app_colors.dart';
import 'package:plant_safe_pet/theme/app_theme.dart';

void main() {
  testWidgets('PlantSafePet renders themed home shell and safety badges', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PlantSafePetApp());

    expect(find.text('PlantSafePet'), findsOneWidget);
    expect(find.text('Pet-safe plant guide'), findsOneWidget);
    expect(find.text('Pet Safe'), findsOneWidget);
    expect(find.text('Mild Caution'), findsOneWidget);
    expect(find.text('Toxic'), findsOneWidget);
  });

  test('AppTheme configures matching light and dark green-and-white schemes', () {
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.light.colorScheme.primary, AppColors.primary);
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.lightBackground);

    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.dark.colorScheme.primary, AppColors.primaryLight);
    expect(AppTheme.dark.scaffoldBackgroundColor, AppColors.darkBackground);
  });
}
