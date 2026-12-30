import 'package:material_ui/material_ui.dart';

import '../models/history_entry.dart';
import '../models/pet_type.dart';
import '../models/plant.dart';
import '../services/plant_database.dart';
import '../theme/app_styles.dart';
import 'plant_detail_screen.dart';

/// Offline Search screen backed by [PlantDatabase] with autocomplete
/// suggestions and pet/safety filtering synced with [selectedPet].
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.selectedPet,
    required this.onSelectPet,
    this.database,
    this.onRecordHistory,
    this.favoriteIds = const {},
    this.onToggleFavorite,
  });

  final PetType selectedPet;
  final ValueChanged<PetType> onSelectPet;
  final PlantDatabase? database;
  final ValueChanged<HistoryEntry>? onRecordHistory;
  final Set<String> favoriteIds;
  final ValueChanged<String>? onToggleFavorite;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final PlantDatabase _database = widget.database ?? PlantDatabase();

  List<Plant> _allPlants = const [];
  String _query = '';
  SafetyLevel? _safetyFilter;
  bool _isLoading = true;
  String? _loadError;
  TextEditingController? _fieldController;

  @override
  void initState() {
    super.initState();
    _loadPlants();
  }

  Future<void> _loadPlants() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final plants = await _database.load();
      if (!mounted) return;
      setState(() {
        _allPlants = plants;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Unable to load the offline plant database.';
      });
    }
  }

  List<Plant> get _filteredPlants {
    return _allPlants.where((plant) {
      if (!plant.matchesQuery(_query)) return false;
      if (_safetyFilter != null &&
          plant.levelFor(widget.selectedPet) != _safetyFilter) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  void _showPlantDetails(Plant plant) {
    widget.onRecordHistory?.call(
      HistoryEntry(
        plantName: plant.commonName,
        scientificName: plant.scientificName,
        petType: widget.selectedPet,
        safetyLevel: plant.levelFor(widget.selectedPet),
        source: 'search',
        timestamp: DateTime.now(),
      ),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => PlantDetailScreen(
          plant: plant,
          selectedPet: widget.selectedPet,
          isFavorite: widget.favoriteIds.contains(plant.id),
          onToggleFavorite: widget.onToggleFavorite == null
              ? null
              : () => widget.onToggleFavorite!(plant.id),
        ),
      ),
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
        Autocomplete<Plant>(
          displayStringForOption: (plant) => plant.commonName,
          optionsBuilder: (textEditingValue) {
            final text = textEditingValue.text.trim();
            if (text.isEmpty) {
              return const Iterable<Plant>.empty();
            }
            return _allPlants.where((plant) => plant.matchesQuery(text));
          },
          onSelected: (plant) {
            setState(() {
              _query = plant.commonName;
            });
          },
          fieldViewBuilder:
              (context, textEditingController, focusNode, onFieldSubmitted) {
            _fieldController = textEditingController;
            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              onChanged: (value) {
                setState(() {
                  _query = value;
                });
              },
              onSubmitted: (_) => onFieldSubmitted(),
              decoration: InputDecoration(
                hintText: 'Search by plant name, scientific name, or symptom...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _fieldController?.clear();
                          setState(() {
                            _query = '';
                          });
                        },
                      ),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            final optionList = options.toList(growable: false);
            return Align(
              alignment: .topLeft,
              child: Material(
                elevation: 4,
                borderRadius: AppRadii.card,
                color: colorScheme.surface,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 240,
                    maxWidth: 600,
                  ),
                  child: ListView.separated(
                    padding: const .symmetric(vertical: AppSpacing.xxs),
                    shrinkWrap: true,
                    itemCount: optionList.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final plant = optionList[index];
                      final level = plant.levelFor(widget.selectedPet);
                      final style = SafetyStyle.of(context, level);

                      return ListTile(
                        dense: true,
                        title: Text(plant.commonName, style: textTheme.titleSmall),
                        subtitle: Text(
                          plant.scientificName,
                          style: textTheme.bodySmall?.copyWith(
                            fontStyle: .italic,
                          ),
                        ),
                        trailing: Icon(
                          style.icon,
                          size: 18,
                          color: style.foreground,
                        ),
                        onTap: () => onSelected(plant),
                      );
                    },
                  ),
                ),
              ),
            );
          },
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
              child: Text(
                'Loading plant database...',
                style: textTheme.bodyMedium,
              ),
            ),
          )
        else if (_loadError != null)
          Container(
            padding: const .symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            decoration: AppStyles.cardDecoration(context),
            child: Column(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 40,
                  color: colorScheme.error,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Could not load plants', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  _loadError!,
                  style: textTheme.bodyMedium,
                  textAlign: .center,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: _loadPlants,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try again'),
                ),
              ],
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
