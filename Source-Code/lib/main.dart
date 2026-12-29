import 'package:material_ui/material_ui.dart';

import 'theme/app_styles.dart';
import 'theme/app_theme.dart';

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
      home: const PlantSafePetHomePage(),
    );
  }
}

class PlantSafePetHomePage extends StatelessWidget {
  const PlantSafePetHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PlantSafePet'),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            Container(
              padding: const .all(AppSpacing.lg),
              decoration: AppStyles.highlightDecoration(context),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.eco_rounded, color: colorScheme.primary, size: 28),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Pet-safe plant guide',
                        style: textTheme.titleLarge?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Clean green-and-white theme ready for upcoming screens.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: AppSpacing.cardPadding,
              decoration: AppStyles.cardDecoration(context),
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text('Safety badge styles', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: SafetyLevel.values
                        .map((level) => _SafetyBadge(level: level))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyBadge extends StatelessWidget {
  const _SafetyBadge({required this.level});

  final SafetyLevel level;

  @override
  Widget build(BuildContext context) {
    final style = SafetyStyle.of(context, level);

    return Container(
      padding: AppSpacing.badgePadding,
      decoration: AppStyles.safetyBadgeDecoration(context, level),
      child: Row(
        mainAxisSize: .min,
        children: [
          Icon(style.icon, size: 16, color: style.foreground),
          const SizedBox(width: 6),
          Text(
            style.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: style.foreground,
                ),
          ),
        ],
      ),
    );
  }
}
