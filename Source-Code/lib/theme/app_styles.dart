import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Shared spacing scale used across PlantSafePet layouts.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  static const EdgeInsets screenPadding = .symmetric(
    horizontal: md,
    vertical: sm,
  );
  static const EdgeInsets cardPadding = .all(md);
  static const EdgeInsets badgePadding = .symmetric(
    horizontal: sm,
    vertical: 6,
  );
}

/// Shared border radii for consistent rounded geometry.
abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;

  static final BorderRadius card = .circular(lg);
  static final BorderRadius button = .circular(md);
  static final BorderRadius input = .circular(md);
  static final BorderRadius chip = .circular(pill);
}

/// Semantic safety levels for plant toxicity badges and callouts.
enum SafetyLevel { safe, caution, toxic, unknown }

/// Resolved foreground/background pair for a [SafetyLevel].
class SafetyStyle {
  const SafetyStyle({
    required this.label,
    required this.foreground,
    required this.background,
    required this.icon,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData icon;

  static SafetyStyle of(BuildContext context, SafetyLevel level) {
    final isDark = Theme.of(context).brightness == .dark;

    return switch (level) {
      SafetyLevel.safe => SafetyStyle(
          label: 'Pet Safe',
          foreground: isDark ? AppColors.safeDark : AppColors.safe,
          background: isDark
              ? AppColors.safeContainerDark
              : AppColors.safeContainer,
          icon: Icons.verified_outlined,
        ),
      SafetyLevel.caution => SafetyStyle(
          label: 'Mild Caution',
          foreground: isDark ? AppColors.cautionDark : AppColors.caution,
          background: isDark
              ? AppColors.cautionContainerDark
              : AppColors.cautionContainer,
          icon: Icons.warning_amber_rounded,
        ),
      SafetyLevel.toxic => SafetyStyle(
          label: 'Toxic',
          foreground: isDark ? AppColors.toxicDark : AppColors.toxic,
          background: isDark
              ? AppColors.toxicContainerDark
              : AppColors.toxicContainer,
          icon: Icons.dangerous_outlined,
        ),
      SafetyLevel.unknown => SafetyStyle(
          label: 'Unknown',
          foreground: isDark
              ? AppColors.darkOnSurfaceVariant
              : AppColors.lightOnSurfaceVariant,
          background: isDark
              ? AppColors.darkSurfaceVariant
              : AppColors.lightSurfaceVariant,
          icon: Icons.help_outline_rounded,
        ),
    };
  }
}

/// Reusable box decorations and visual helpers built on the active theme.
abstract final class AppStyles {
  /// Flat bordered surface card suited for plant lists and info panels.
  static BoxDecoration cardDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return BoxDecoration(
      color: colorScheme.surface,
      borderRadius: AppRadii.card,
      border: .all(color: colorScheme.outlineVariant),
    );
  }

  /// Soft green-tinted hero panel for headers and featured safety notes.
  static BoxDecoration highlightDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return BoxDecoration(
      color: colorScheme.primaryContainer,
      borderRadius: .circular(AppRadii.xl),
      border: .all(color: colorScheme.primary.withValues(alpha: 0.14)),
    );
  }

  /// Pill decoration matching a plant's [SafetyLevel].
  static BoxDecoration safetyBadgeDecoration(
    BuildContext context,
    SafetyLevel level,
  ) {
    final style = SafetyStyle.of(context, level);
    return BoxDecoration(
      color: style.background,
      borderRadius: AppRadii.chip,
      border: .all(color: style.foreground.withValues(alpha: 0.22)),
    );
  }
}
