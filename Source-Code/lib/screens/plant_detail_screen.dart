import 'package:material_ui/material_ui.dart';

import '../models/pet_type.dart';
import '../models/plant.dart';
import '../theme/app_styles.dart';

/// Detailed view showing plant name, visual header, scientific name,
/// description, identification details, and per-pet toxicity guidance.
class PlantDetailScreen extends StatefulWidget {
  const PlantDetailScreen({
    super.key,
    required this.plant,
    required this.selectedPet,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  final Plant plant;
  final PetType selectedPet;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  late bool _isFavorite = widget.isFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final activeLevel = widget.plant.levelFor(widget.selectedPet);
    final activeStyle = SafetyStyle.of(context, activeLevel);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.plant.commonName),
        actions: [
          if (widget.onToggleFavorite != null)
            IconButton(
              tooltip:
                  _isFavorite ? 'Remove from favorites' : 'Save to favorites',
              icon: Icon(
                _isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: _isFavorite ? colorScheme.error : null,
              ),
              onPressed: () {
                setState(() => _isFavorite = !_isFavorite);
                widget.onToggleFavorite!();
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                Container(
                  padding: const .all(AppSpacing.lg),
                  decoration: AppStyles.highlightDecoration(context),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Center(
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            shape: .circle,
                            border: .all(
                              color: colorScheme.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Icon(
                            Icons.local_florist_rounded,
                            size: 54,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        widget.plant.commonName,
                        style: textTheme.headlineSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.plant.scientificName,
                        style: textTheme.titleMedium?.copyWith(
                          fontStyle: .italic,
                          color: colorScheme.onPrimaryContainer.withValues(
                            alpha: 0.85,
                          ),
                        ),
                      ),
                      if (widget.plant.aliases.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Also known as: ${widget.plant.aliases.join(', ')}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onPrimaryContainer.withValues(
                              alpha: 0.78,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: AppSpacing.badgePadding,
                        decoration: AppStyles.safetyBadgeDecoration(
                          context,
                          activeLevel,
                        ),
                        child: Row(
                          mainAxisSize: .min,
                          children: [
                            Icon(
                              activeStyle.icon,
                              size: 16,
                              color: activeStyle.foreground,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${widget.selectedPet.label}: ${activeStyle.label}',
                              style: textTheme.labelMedium?.copyWith(
                                color: activeStyle.foreground,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _DetailSectionCard(
                  icon: Icons.info_outline_rounded,
                  title: 'Description',
                  body: widget.plant.description,
                ),
                const SizedBox(height: AppSpacing.md),
                _DetailSectionCard(
                  icon: Icons.biotech_outlined,
                  title: 'Identification details',
                  body: widget.plant.identificationTips,
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: AppSpacing.cardPadding,
                  decoration: AppStyles.cardDecoration(context),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text('Safety by pet', style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final pet in PetType.values)
                            _PetSafetyBadge(
                              pet: pet,
                              level: widget.plant.levelFor(pet),
                            ),
                        ],
                      ),
                      const Divider(height: AppSpacing.lg),
                      Text('Dangerous plant parts', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      if (widget.plant.dangerousParts.isEmpty)
                        Text(
                          'None known (non-toxic)',
                          style: textTheme.bodyMedium,
                        )
                      else
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final part in widget.plant.dangerousParts)
                              Chip(
                                avatar: Icon(
                                  Icons.warning_amber_rounded,
                                  size: 16,
                                  color: colorScheme.error,
                                ),
                                label: Text(part),
                              ),
                          ],
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Toxic principles', style: textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(widget.plant.toxicPrinciples, style: textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Possible symptoms by pet', style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.xs),
                      for (final pet in PetType.values) ...[
                        Row(
                          crossAxisAlignment: .start,
                          children: [
                            Icon(pet.icon, size: 16, color: colorScheme.primary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: textTheme.bodyMedium,
                                  children: [
                                    TextSpan(
                                      text: '${pet.label}: ',
                                      style: textTheme.labelMedium,
                                    ),
                                    TextSpan(text: widget.plant.symptomsFor(pet)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Text('Notes', style: textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(widget.plant.notes, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  const _DetailSectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: AppStyles.cardDecoration(context),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: colorScheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(title, style: textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _PetSafetyBadge extends StatelessWidget {
  const _PetSafetyBadge({
    required this.pet,
    required this.level,
  });

  final PetType pet;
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
          Icon(pet.icon, size: 15, color: style.foreground),
          const SizedBox(width: 5),
          Text(
            '${pet.label}: ${style.label}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: style.foreground,
                ),
          ),
        ],
      ),
    );
  }
}
