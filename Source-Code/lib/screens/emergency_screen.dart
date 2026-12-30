import 'package:material_ui/material_ui.dart';

import '../models/pet_type.dart';
import '../models/plant.dart';
import '../services/plant_database.dart';
import '../theme/app_styles.dart';
import 'plant_detail_screen.dart';

/// Emergency screen explaining immediate steps if a pet chews a plant,
/// quick suspected-plant lookup, and veterinary contact guidance.
class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({
    super.key,
    this.selectedPet = PetType.dogs,
    this.database,
  });

  final PetType selectedPet;
  final PlantDatabase? database;

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  late final PlantDatabase _database = widget.database ?? PlantDatabase();

  List<Plant> _allPlants = const [];
  Plant? _selectedPlant;

  @override
  void initState() {
    super.initState();
    _loadPlants();
  }

  Future<void> _loadPlants() async {
    final plants = await _database.load();
    if (!mounted) return;
    setState(() {
      _allPlants = plants;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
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
                      'If your pet chewed or swallowed a plant, stay calm and contact a veterinarian immediately.',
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
              Text('Check suspected plant', style: textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Search the plant your pet chewed to see toxicity and symptoms.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Autocomplete<Plant>(
                displayStringForOption: (plant) => plant.commonName,
                optionsBuilder: (textEditingValue) {
                  final text = textEditingValue.text.trim();
                  if (text.isEmpty) {
                    return const Iterable<Plant>.empty();
                  }
                  return _allPlants.where((p) => p.matchesQuery(text));
                },
                onSelected: (plant) {
                  setState(() => _selectedPlant = plant);
                },
                fieldViewBuilder:
                    (context, controller, focusNode, onFieldSubmitted) {
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    onSubmitted: (_) {
                      final text = controller.text.trim();
                      if (text.isEmpty) return;
                      final match = _allPlants.cast<Plant?>().firstWhere(
                            (p) => p!.matchesQuery(text),
                            orElse: () => null,
                          );
                      setState(() => _selectedPlant = match);
                    },
                    decoration: InputDecoration(
                      hintText: 'Type suspected plant name...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _selectedPlant == null
                          ? null
                          : IconButton(
                              tooltip: 'Clear',
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                controller.clear();
                                setState(() => _selectedPlant = null);
                              },
                            ),
                    ),
                  );
                },
              ),
              if (_selectedPlant != null) ...[
                const SizedBox(height: AppSpacing.sm),
                _SuspectedPlantSummary(
                  plant: _selectedPlant!,
                  selectedPet: widget.selectedPet,
                  onViewDetails: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => PlantDetailScreen(
                          plant: _selectedPlant!,
                          selectedPet: widget.selectedPet,
                        ),
                      ),
                    );
                  },
                ),
              ],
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
                text:
                    'Move your pet away from the plant and gently remove any remaining pieces from their mouth.',
              ),
              const SizedBox(height: AppSpacing.xs),
              const _StepRow(
                step: '2',
                text:
                    'Save a leaf, stem, or clear photo of the plant so your vet can identify the exact species.',
              ),
              const SizedBox(height: AppSpacing.xs),
              const _StepRow(
                step: '3',
                text:
                    'If your pet has oral irritation, rinse their mouth gently with clean water—do not force them to drink.',
              ),
              const SizedBox(height: AppSpacing.xs),
              const _StepRow(
                step: '4',
                text:
                    'Note your pet\'s species, approximate weight, time of exposure, and any symptoms.',
              ),
              const SizedBox(height: AppSpacing.xs),
              const _StepRow(
                step: '5',
                text:
                    'Do not induce vomiting or give home remedies unless explicitly instructed by a veterinarian.',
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
              Row(
                children: [
                  Icon(
                    Icons.local_hospital_outlined,
                    color: toxicStyle.foreground,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Veterinary contact guidance',
                      style: textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Call your primary veterinarian or nearest 24-hour emergency animal hospital first. Have the plant name, photo, and your pet\'s weight ready.',
                style: textTheme.bodyMedium,
              ),
              const Divider(height: AppSpacing.lg),
              _VetContactRow(
                icon: Icons.phone_in_talk_outlined,
                color: colorScheme.primary,
                title: 'ASPCA Animal Poison Control',
                subtitle: '(888) 426-4435 — 24/7 veterinary toxicology hotline',
              ),
              const SizedBox(height: AppSpacing.xs),
              _VetContactRow(
                icon: Icons.support_agent_outlined,
                color: colorScheme.primary,
                title: 'Pet Poison Helpline',
                subtitle: '(855) 764-7661 — 24/7 animal poison consultation',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SuspectedPlantSummary extends StatelessWidget {
  const _SuspectedPlantSummary({
    required this.plant,
    required this.selectedPet,
    required this.onViewDetails,
  });

  final Plant plant;
  final PetType selectedPet;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final level = plant.levelFor(selectedPet);
    final style = SafetyStyle.of(context, level);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: style.background.withValues(alpha: 0.45),
        borderRadius: AppRadii.card,
        border: .all(color: style.foreground.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(plant.commonName, style: textTheme.titleMedium),
                    Text(
                      plant.scientificName,
                      style: textTheme.bodySmall?.copyWith(fontStyle: .italic),
                    ),
                  ],
                ),
              ),
              Container(
                padding: AppSpacing.badgePadding,
                decoration: AppStyles.safetyBadgeDecoration(context, level),
                child: Text(
                  '${selectedPet.label}: ${style.label}',
                  style: textTheme.labelSmall?.copyWith(
                    color: style.foreground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            plant.symptomsFor(selectedPet),
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: .centerRight,
            child: TextButton(
              onPressed: onViewDetails,
              child: const Text('View full details'),
            ),
          ),
        ],
      ),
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

class _VetContactRow extends StatelessWidget {
  const _VetContactRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: .start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(title, style: textTheme.titleSmall),
              Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
