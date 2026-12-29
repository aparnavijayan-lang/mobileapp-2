import 'package:material_ui/material_ui.dart';

import '../models/pet_type.dart';
import '../models/plant.dart';
import '../services/plant_database.dart';
import '../theme/app_styles.dart';

/// Offline Search screen backed by [PlantDatabase] and synced with [selectedPet].
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.selectedPet,
    required this.onSelectPet,
    this.database,
  });

  final PetType selectedPet;
  final ValueChanged<PetType> onSelectPet;
  final PlantDatabase? database;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final PlantDatabase _database = widget.database ?? PlantDatabase();
  final TextEditingController _queryController = TextEditingController();

  List<Plant> _allPlants = const [];
  SafetyLevel? _safetyFilter;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlants();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _loadPlants() async {
    final plants = await _database.load();
    if (!mounted) return;
    setState(() {
      _allPlants = plants;
      _isLoading = false;
    });
  }

  List<Plant> get _filteredPlants {
    final query = _queryController.text;
    return _allPlants.where((plant) {
      if (!plant.matchesQuery(query)) return false;
      if (_safetyFilter != null &&
          plant.levelFor(widget.selectedPet) != _safetyFilter) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  void _showPlantDetails(Plant plant) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _PlantDetailSheet(plant: plant),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final results = _filteredPlants;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        TextField(
          controller: _queryController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search by plant name, scientific name, or symptom...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _queryController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _queryController.clear();
                      setState(() {});
                    },
                  ),
          ),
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
                  color: widget.selectedPet == pet
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                label: Text(pet.label),
                selected: widget.selectedPet == pet,
                onSelected: (_) => widget.onSelectPet(pet),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            FilterChip(
              label: const Text('All'),
              selected: _safetyFilter == null,
              onSelected: (_) => setState(() => _safetyFilter = null),
            ),
            for (final level in SafetyLevel.values)
              FilterChip(
                label: Text(SafetyStyle.of(context, level).label),
                selected: _safetyFilter == level,
                onSelected: (selected) {
                  setState(() {
                    _safetyFilter = selected ? level : null;
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (_isLoading)
          Padding(
            padding: const .symmetric(vertical: AppSpacing.xl),
            child: Center(
              child: Text('Loading plant database...', style: textTheme.bodyMedium),
            ),
          )
        else if (results.isEmpty)
          Container(
            padding: const .symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            decoration: AppStyles.cardDecoration(context),
            child: Column(
              children: [
                Icon(
                  Icons.local_florist_outlined,
                  size: 40,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('No matching plants', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Try another common or scientific name, or clear the safety filter.',
                  style: textTheme.bodyMedium,
                  textAlign: .center,
                ),
              ],
            ),
          )
        else ...[
          Text(
            '${results.length} plants for ${widget.selectedPet.label}',
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final plant in results) ...[
            _PlantCard(
              plant: plant,
              pet: widget.selectedPet,
              onTap: () => _showPlantDetails(plant),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ],
    );
  }
}

class _PlantCard extends StatelessWidget {
  const _PlantCard({
    required this.plant,
    required this.pet,
    required this.onTap,
  });

  final Plant plant;
  final PetType pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final level = plant.levelFor(pet);
    final style = SafetyStyle.of(context, level);

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(plant.commonName, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      plant.scientificName,
                      style: textTheme.bodySmall?.copyWith(
                        fontStyle: .italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: AppSpacing.badgePadding,
                decoration: AppStyles.safetyBadgeDecoration(context, level),
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    Icon(style.icon, size: 15, color: style.foreground),
                    const SizedBox(width: 5),
                    Text(
                      style.label,
                      style: textTheme.labelSmall?.copyWith(
                        color: style.foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlantDetailSheet extends StatelessWidget {
  const _PlantDetailSheet({required this.plant});

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const .fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Text(plant.commonName, style: textTheme.headlineSmall),
          Text(
            plant.scientificName,
            style: textTheme.bodyMedium?.copyWith(fontStyle: .italic),
          ),
          if (plant.aliases.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Also known as: ${plant.aliases.join(', ')}',
              style: textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final pet in PetType.values)
                _PetSafetyPill(
                  pet: pet,
                  level: plant.levelFor(pet),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Toxic principles', style: textTheme.titleSmall),
          Text(plant.toxicPrinciples, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Text('Possible symptoms', style: textTheme.titleSmall),
          Text(plant.symptoms, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Text('Notes', style: textTheme.titleSmall),
          Text(plant.notes, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _PetSafetyPill extends StatelessWidget {
  const _PetSafetyPill({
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
