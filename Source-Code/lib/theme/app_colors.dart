import 'package:material_ui/material_ui.dart';

/// Brand, surface, and semantic pet-safety colors for PlantSafePet.
abstract final class AppColors {
  // Brand greens
  static const Color primary = Color(0xFF2E7D32);
  static const Color primaryDark = Color(0xFF1B5E20);
  static const Color primaryLight = Color(0xFF81C784);
  static const Color primaryContainer = Color(0xFFE8F5E9);
  static const Color primaryContainerDark = Color(0xFF1D3B22);

  // Secondary sage accents
  static const Color secondary = Color(0xFF4A7C59);
  static const Color secondaryContainer = Color(0xFFDCEEE0);
  static const Color secondaryContainerDark = Color(0xFF233829);

  // Light surfaces (crisp white with subtle botanical tint)
  static const Color lightBackground = Color(0xFFF6FAF6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF4EE);
  static const Color lightOutline = Color(0xFFD2DDD3);
  static const Color lightOutlineVariant = Color(0xFFE4ECE4);
  static const Color lightOnSurface = Color(0xFF14261C);
  static const Color lightOnSurfaceVariant = Color(0xFF4B6052);

  // Dark surfaces (deep botanical charcoal)
  static const Color darkBackground = Color(0xFF0F1712);
  static const Color darkSurface = Color(0xFF16211A);
  static const Color darkSurfaceVariant = Color(0xFF1F2E24);
  static const Color darkOutline = Color(0xFF334739);
  static const Color darkOutlineVariant = Color(0xFF26362B);
  static const Color darkOnSurface = Color(0xFFE6EFE7);
  static const Color darkOnSurfaceVariant = Color(0xFFA7BBAE);

  // Semantic pet-safety colors (light)
  static const Color safe = Color(0xFF2E7D32);
  static const Color safeContainer = Color(0xFFE8F5E9);
  static const Color caution = Color(0xFFB45309);
  static const Color cautionContainer = Color(0xFFFEF3C7);
  static const Color toxic = Color(0xFFB91C1C);
  static const Color toxicContainer = Color(0xFFFEE2E2);

  // Semantic pet-safety colors (dark)
  static const Color safeDark = Color(0xFF81C784);
  static const Color safeContainerDark = Color(0xFF1B3A21);
  static const Color cautionDark = Color(0xFFFCD34D);
  static const Color cautionContainerDark = Color(0xFF3D2E0A);
  static const Color toxicDark = Color(0xFFFCA5A5);
  static const Color toxicContainerDark = Color(0xFF3F1414);

  /// Light Material 3 color scheme.
  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: .light,
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: primaryContainer,
    onPrimaryContainer: primaryDark,
    secondary: secondary,
    onSecondary: Colors.white,
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: lightOnSurface,
    tertiary: Color(0xFF2B6CB0),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFE6F0FA),
    onTertiaryContainer: Color(0xFF1A365D),
    error: toxic,
    onError: Colors.white,
    errorContainer: toxicContainer,
    onErrorContainer: Color(0xFF7F1D1D),
    surface: lightSurface,
    onSurface: lightOnSurface,
    onSurfaceVariant: lightOnSurfaceVariant,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFF9FCF9),
    surfaceContainer: lightBackground,
    surfaceContainerHigh: lightSurfaceVariant,
    surfaceContainerHighest: Color(0xFFE4ECE4),
    outline: lightOutline,
    outlineVariant: lightOutlineVariant,
    shadow: Color(0x1414261C),
    scrim: Color(0x66000000),
    inverseSurface: Color(0xFF1E3024),
    onInverseSurface: Color(0xFFEBF4EC),
    inversePrimary: primaryLight,
  );

  /// Dark Material 3 color scheme.
  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: .dark,
    primary: primaryLight,
    onPrimary: Color(0xFF0A2E10),
    primaryContainer: primaryContainerDark,
    onPrimaryContainer: Color(0xFFC8E6C9),
    secondary: Color(0xFF9EC4A8),
    onSecondary: Color(0xFF13291A),
    secondaryContainer: secondaryContainerDark,
    onSecondaryContainer: darkOnSurface,
    tertiary: Color(0xFF90CAF9),
    onTertiary: Color(0xFF0D2A42),
    tertiaryContainer: Color(0xFF1B3A54),
    onTertiaryContainer: Color(0xFFDCEEFF),
    error: toxicDark,
    onError: Color(0xFF450A0A),
    errorContainer: toxicContainerDark,
    onErrorContainer: Color(0xFFFECACA),
    surface: darkSurface,
    onSurface: darkOnSurface,
    onSurfaceVariant: darkOnSurfaceVariant,
    surfaceContainerLowest: Color(0xFF0B120E),
    surfaceContainerLow: darkBackground,
    surfaceContainer: darkSurface,
    surfaceContainerHigh: darkSurfaceVariant,
    surfaceContainerHighest: Color(0xFF283A2E),
    outline: darkOutline,
    outlineVariant: darkOutlineVariant,
    shadow: Color(0x66000000),
    scrim: Color(0x99000000),
    inverseSurface: Color(0xFFE6EFE7),
    onInverseSurface: Color(0xFF14261C),
    inversePrimary: primary,
  );
}
