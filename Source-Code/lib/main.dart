import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';
import 'widgets/app_shell.dart';

void main() {
  runApp(const PlantSafePetApp());
}

class PlantSafePetApp extends StatelessWidget {
  const PlantSafePetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlantSafePet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: .system,
      home: const AppShell(),
    );
  }
}
