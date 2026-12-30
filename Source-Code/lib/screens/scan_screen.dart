import 'package:material_ui/material_ui.dart';

import '../models/history_entry.dart';
import '../models/pet_type.dart';
import '../models/plant.dart';
import '../services/image_picker_service.dart';
import '../services/plant_database.dart';
import '../services/toxicity_checker.dart';
import '../theme/app_styles.dart';
import 'plant_detail_screen.dart';

/// Scan screen supporting camera/gallery image selection and connecting
/// plant identification with [ToxicityChecker] to display safety results.
class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    this.selectedPet = PetType.dogs,
    this.imagePickerService,
    this.toxicityChecker,
    this.onRecordHistory,
  });

  final PetType selectedPet;
  final PlantImagePickerService? imagePickerService;
  final ToxicityChecker? toxicityChecker;
  final ValueChanged<HistoryEntry>? onRecordHistory;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final PlantImagePickerService _pickerService =
      widget.imagePickerService ?? PlantImagePickerService();
  late final ToxicityChecker _toxicityChecker =
      widget.toxicityChecker ?? ToxicityChecker();
  late final PlantDatabase _database = PlantDatabase();

  final TextEditingController _nameController = TextEditingController();

  PickedPlantImage? _selectedImage;
  ToxicityCheckResult? _checkResult;
  List<Plant> _safeAlternatives = const [];
  bool _isPicking = false;
  bool _isChecking = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);

    try {
      final image = fromCamera
          ? await _pickerService.pickFromCamera()
          : await _pickerService.pickFromGallery();
      if (!mounted) return;
      if (image != null) {
        final inferredQuery = _inferPlantQueryFromFilename(image.name);
        setState(() {
          _selectedImage = image;
          if (inferredQuery.isNotEmpty) {
            _nameController.text = inferredQuery;
          }
        });
        if (inferredQuery.isNotEmpty) {
          await _runToxicityCheck(inferredQuery);
        }
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            fromCamera
                ? 'Camera is unavailable on this device. Try choosing from gallery.'
                : 'Unable to open gallery. Please check permissions.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  String _inferPlantQueryFromFilename(String filename) {
    final base = filename.split('.').first.replaceAll(RegExp(r'[_-]+'), ' ');
    final words = base
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && !RegExp(r'^\d+$').hasMatch(w))
        .toList();
    return words.join(' ').trim();
  }

  Future<void> _runToxicityCheck(String query) async {
    if (_isChecking) return;
    setState(() => _isChecking = true);

    final result = await _toxicityChecker.checkByName(query);
    final status = result.statusFor(widget.selectedPet);
    final alternatives = status == SafetyLevel.safe
        ? const <Plant>[]
        : await _database.safeAlternativesFor(
            widget.selectedPet,
            excludePlantId: result.plant?.id,
          );
    if (!mounted) return;
    widget.onRecordHistory?.call(
      HistoryEntry(
        plantName: result.plant?.commonName ??
            (query.trim().isEmpty ? 'Unknown plant' : query.trim()),
        scientificName: result.plant?.scientificName ?? '',
        petType: widget.selectedPet,
        safetyLevel: status,
        source: 'scan',
        timestamp: DateTime.now(),
      ),
    );
    setState(() {
      _checkResult = result;
      _safeAlternatives = alternatives;
      _isChecking = false;
    });
  }

  void _clearImage() {
    _nameController.clear();
    setState(() {
      _selectedImage = null;
      _checkResult = null;
      _safeAlternatives = const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        Container(
          padding: AppSpacing.cardPadding,
          decoration: AppStyles.cardDecoration(context),
          child: Column(
            children: [
              if (_selectedImage == null) ...[
                const SizedBox(height: AppSpacing.md),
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
                  'Take a photo or choose one from your gallery to check pet safety.',
                  style: textTheme.bodyMedium,
                  textAlign: .center,
                ),
                const SizedBox(height: AppSpacing.lg),
              ] else ...[
                ClipRRect(
                  borderRadius: AppRadii.card,
                  child: Image.memory(
                    _selectedImage!.bytes,
                    height: 200,
                    width: double.infinity,
                    fit: .cover,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        _selectedImage!.name,
                        style: textTheme.titleSmall,
                        overflow: .ellipsis,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _isPicking ? null : _clearImage,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Clear'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                alignment: .center,
                children: [
                  FilledButton.icon(
                    onPressed:
                        _isPicking ? null : () => _pickImage(fromCamera: true),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(
                      _selectedImage == null ? 'Take photo' : 'Retake photo',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed:
                        _isPicking ? null : () => _pickImage(fromCamera: false),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Choose from gallery'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      onSubmitted: _runToxicityCheck,
                      decoration: const InputDecoration(
                        hintText: 'Enter plant name to check safety...',
                        prefixIcon: Icon(Icons.eco_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FilledButton(
                    onPressed: _isChecking
                        ? null
                        : () => _runToxicityCheck(_nameController.text),
                    child: Text(_isChecking ? 'Checking...' : 'Check'),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_checkResult != null) ...[
          const SizedBox(height: AppSpacing.md),
          _SafetyResultCard(
            result: _checkResult!,
            selectedPet: widget.selectedPet,
            alternatives: _safeAlternatives,
            onViewDetails: _checkResult!.plant == null
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => PlantDetailScreen(
                          plant: _checkResult!.plant!,
                          selectedPet: widget.selectedPet,
                        ),
                      ),
                    );
                  },
          ),
        ],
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
                  'Tip: Capture leaves, flowers, or stems in bright natural light for the clearest view.',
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

class _SafetyResultCard extends StatelessWidget {
  const _SafetyResultCard({
    required this.result,
    required this.selectedPet,
    required this.alternatives,
    this.onViewDetails,
  });

  final ToxicityCheckResult result;
  final PetType selectedPet;
  final List<Plant> alternatives;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final plant = result.plant;
    final activeLevel = result.statusFor(selectedPet);
    final activeStyle = SafetyStyle.of(context, activeLevel);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: AppStyles.cardDecoration(context),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      plant?.commonName ?? 'Unknown plant',
                      style: textTheme.titleLarge,
                    ),
                    if (plant != null)
                      Text(
                        plant.scientificName,
                        style: textTheme.bodySmall?.copyWith(
                          fontStyle: .italic,
                        ),
                      )
                    else
                      Text(
                        'No exact match found in the offline database.',
                        style: textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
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
                      activeStyle.label,
                      style: textTheme.labelMedium?.copyWith(
                        color: activeStyle.foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final pet in PetType.values)
                _PetStatusChip(
                  pet: pet,
                  level: result.statusFor(pet),
                ),
            ],
          ),
          if (alternatives.isNotEmpty) ...[
            const Divider(height: AppSpacing.lg),
            Text(
              'Pet-safe alternatives for ${selectedPet.label}',
              style: textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final alt in alternatives)
                  ActionChip(
                    avatar: const Icon(Icons.verified_outlined, size: 16),
                    label: Text(alt.commonName),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => PlantDetailScreen(
                            plant: alt,
                            selectedPet: selectedPet,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
          if (onViewDetails != null) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onViewDetails,
                icon: const Icon(Icons.info_outline_rounded),
                label: const Text('View full details'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PetStatusChip extends StatelessWidget {
  const _PetStatusChip({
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
