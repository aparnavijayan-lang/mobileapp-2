import 'package:material_ui/material_ui.dart';

/// Consistent Material 3 typography scale for PlantSafePet.
/// Uses platform system fonts so the app stays offline-first and lightweight.
abstract final class AppTypography {
  static TextTheme build(ColorScheme colorScheme) {
    final onSurface = colorScheme.onSurface;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;

    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: .w700,
        height: 1.18,
        letterSpacing: -0.6,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: .w700,
        height: 1.24,
        letterSpacing: -0.4,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: .w700,
        height: 1.28,
        letterSpacing: -0.25,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: .w600,
        height: 1.3,
        letterSpacing: -0.15,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: .w600,
        height: 1.35,
        letterSpacing: 0.0,
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: .w600,
        height: 1.35,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: .w400,
        height: 1.5,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: .w400,
        height: 1.45,
        letterSpacing: 0.15,
        color: onSurfaceVariant,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: .w400,
        height: 1.4,
        letterSpacing: 0.2,
        color: onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: .w600,
        height: 1.2,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: .w600,
        height: 1.2,
        letterSpacing: 0.25,
        color: onSurface,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: .w600,
        height: 1.2,
        letterSpacing: 0.35,
        color: onSurfaceVariant,
      ),
    );
  }
}
