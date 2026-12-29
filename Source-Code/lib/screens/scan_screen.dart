import 'package:material_ui/material_ui.dart';

import '../theme/app_styles.dart';

/// Placeholder Scan screen for upcoming plant identification flow.
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        Container(
          padding: const .symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xxl,
          ),
          decoration: AppStyles.cardDecoration(context),
          child: Column(
            children: [
              Container(
                padding: const .all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: .circle,
                ),
                child: Icon(
                  Icons.document_scanner_outlined,
                  size: 48,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Identify a plant',
                style: textTheme.headlineSmall,
                textAlign: .center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Camera and photo lookup will live here so you can check plant safety in seconds.',
                style: textTheme.bodyMedium,
                textAlign: .center,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Scanner coming soon'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: AppSpacing.cardPadding,
          decoration: AppStyles.highlightDecoration(context),
          child: Row(
            crossAxisAlignment: .start,
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Tip: Capture leaves, flowers, or stems in bright natural light for the most accurate match.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
