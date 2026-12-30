import 'package:material_ui/material_ui.dart';

import '../models/history_entry.dart';
import '../models/pet_type.dart';
import '../theme/app_styles.dart';

/// Clean Home Dashboard featuring welcome banner, pet selector,
/// primary scan button, and concise plant safety guidance.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.selectedPet,
    required this.onSelectPet,
    this.onNavigate,
    this.recentHistory = const [],
  });

  final PetType selectedPet;
  final ValueChanged<PetType> onSelectPet;
  final ValueChanged<int>? onNavigate;
  final List<HistoryEntry> recentHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        _WelcomeBanner(selectedPet: selectedPet),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: AppSpacing.cardPadding,
          decoration: AppStyles.cardDecoration(context),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text('Who are we protecting?', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Choose your pet to tailor plant safety notes.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final pet in PetType.values)
                    ChoiceChip(
                      avatar: Icon(
                        pet.icon,
                        size: 18,
                        color: selectedPet == pet
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                      ),
                      label: Text(pet.label),
                      selected: selectedPet == pet,
                      onSelected: (_) => onSelectPet(pet),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onNavigate == null ? null : () => onNavigate!(1),
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: const Text('Scan a plant'),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onNavigate == null ? null : () => onNavigate!(2),
            icon: const Icon(Icons.search_rounded),
            label: const Text('Search plant guide'),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: AppSpacing.cardPadding,
          decoration: AppStyles.cardDecoration(context),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text('Safety guide', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              const _SafetyInfoRow(
                level: SafetyLevel.safe,
                description: 'Non-toxic to pets under normal exposure.',
              ),
              const Divider(height: AppSpacing.lg),
              const _SafetyInfoRow(
                level: SafetyLevel.caution,
                description: 'May cause mild upset if chewed or ingested.',
              ),
              const Divider(height: AppSpacing.lg),
              const _SafetyInfoRow(
                level: SafetyLevel.toxic,
                description: 'Potentially dangerous—keep away from pets.',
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
              Icon(selectedPet.icon, color: colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      selectedPet.tipTitle,
                      style: textTheme.titleSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      selectedPet.tipBody,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.88,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (recentHistory.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: AppSpacing.cardPadding,
            decoration: AppStyles.cardDecoration(context),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text('Recent checks', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                for (final entry in recentHistory.take(5)) ...[
                  _HistoryRow(entry: entry),
                  if (entry != recentHistory.take(5).last)
                    const Divider(height: AppSpacing.md),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Card(
          child: ListTile(
            leading: Icon(Icons.emergency_outlined, color: colorScheme.error),
            title: const Text('Suspected ingestion?'),
            subtitle:
                const Text('Open immediate first-aid steps and vet contacts.'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onNavigate == null ? null : () => onNavigate!(3),
          ),
        ),
      ],
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.selectedPet});

  final PetType selectedPet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const .all(AppSpacing.lg),
      decoration: AppStyles.highlightDecoration(context),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: colorScheme.surface,
            child: Icon(
              Icons.eco_rounded,
              color: colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  'Welcome to PlantSafePet',
                  style: textTheme.titleLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  selectedPet.subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onPrimaryContainer.withValues(
                      alpha: 0.82,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = SafetyStyle.of(context, entry.safetyLevel);
    final date = entry.timestamp;
    final dateText =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return Row(
      children: [
        Icon(
          entry.source == 'scan'
              ? Icons.qr_code_scanner_rounded
              : Icons.search_rounded,
          size: 18,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(entry.plantName, style: textTheme.titleSmall),
              Text(
                '${entry.petType.label} • $dateText',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Container(
          padding: AppSpacing.badgePadding,
          decoration: AppStyles.safetyBadgeDecoration(
            context,
            entry.safetyLevel,
          ),
          child: Text(
            style.label,
            style: textTheme.labelSmall?.copyWith(color: style.foreground),
          ),
        ),
      ],
    );
  }
}

class _SafetyInfoRow extends StatelessWidget {
  const _SafetyInfoRow({
    required this.level,
    required this.description,
  });

  final SafetyLevel level;
  final String description;

  @override
  Widget build(BuildContext context) {
    final style = SafetyStyle.of(context, level);

    return Row(
      crossAxisAlignment: .center,
      children: [
        Container(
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
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            description,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
