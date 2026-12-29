import 'package:flutter_test/flutter_test.dart';

import 'package:plant_safe_pet/main.dart';

void main() {
  testWidgets('PlantSafePet app renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PlantSafePetApp());

    expect(find.text('PlantSafePet'), findsOneWidget);
    expect(find.text('PlantSafePet setup complete'), findsOneWidget);
  });
}
