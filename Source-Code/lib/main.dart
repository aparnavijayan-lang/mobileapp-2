import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const PlantSafePetApp());
}

class PlantSafePetApp extends StatelessWidget {
  const PlantSafePetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlantSafePet',
      theme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: Colors.green,
          brightness: .light,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: Colors.green,
          brightness: .dark,
        ),
      ),
      home: const PlantSafePetHomePage(),
    );
  }
}

class PlantSafePetHomePage extends StatelessWidget {
  const PlantSafePetHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PlantSafePet'),
      ),
      body: const Center(
        child: Text('PlantSafePet setup complete'),
      ),
    );
  }
}
