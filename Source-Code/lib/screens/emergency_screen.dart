import 'package:material_ui/material_ui.dart';

import '../theme/app_styles.dart';

/// Emergency screen with immediate guidance if a pet ingests a toxic plant.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final toxicStyle = SafetyStyle.of(context, SafetyLevel.toxic);

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        Container(
          padding: const .all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: toxicStyle.background,
            borderRadius: .circular(AppRadii.xl),
            border: .all(color: toxicStyle.foreground.withValues(alpha: 0.25)),
          ),
          child: Row(
            crossAxisAlignment: .start,
            children: [
              Icon(
                Icons.emergency_rounded,
                color: toxicStyle.foreground,
                size: 30,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      'Act quickly',
                      style: textTheme.titleLarge?.copyWith(
                        color: toxicStyle.foreground,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'If your pet chewed or swallowed an unknown plant, contact a veterinarian immediately.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: toxicStyle.foreground.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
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
              Text('Immediate steps', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              const _StepRow(
                step: '1',
                text: 'Remove remaining plant pieces from your pet safely.',
              ),
              const SizedBox(height: AppSpacing.xs),
              const _StepRow(
                step: '2',
                text: 'Save a leaf or photo of the plant for identification.',
              ),
              const SizedBox(height: AppSpacing.xs),
              const _StepRow(
                step: '3',
                text: 'Note your pet\'s weight, time of exposure, and symptoms.',
              ),
              const SizedBox(height: AppSpacing.xs),
              const _StepRow(
                step: '4',
                text: 'Do not induce vomiting unless instructed by a vet.',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: ListTile(
            leading: Icon(Icons.local_hospital_outlined, color: toxicStyle.foreground),
            title: const Text('Veterinary contacts'),
            subtitle: const Text('Save your local vet and emergency clinic numbers here.'),
          ),
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.text});

  final String step;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: .start,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.primary,
          child: Text(step, style: theme.textTheme.labelSmall),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}
