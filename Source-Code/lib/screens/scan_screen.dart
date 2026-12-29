import 'package:material_ui/material_ui.dart';

import '../services/image_picker_service.dart';
import '../theme/app_styles.dart';

/// Scan screen supporting camera and gallery image selection for plants.
class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    this.imagePickerService,
  });

  final PlantImagePickerService? imagePickerService;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final PlantImagePickerService _pickerService =
      widget.imagePickerService ?? PlantImagePickerService();

  PickedPlantImage? _selectedImage;
  bool _isPicking = false;

  Future<void> _pickImage({required bool fromCamera}) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);

    try {
      final image = fromCamera
          ? await _pickerService.pickFromCamera()
          : await _pickerService.pickFromGallery();
      if (!mounted) return;
      if (image != null) {
        setState(() => _selectedImage = image);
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

  void _clearImage() {
    setState(() => _selectedImage = null);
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
                  'Take a photo or choose one from your gallery to inspect a plant.',
                  style: textTheme.bodyMedium,
                  textAlign: .center,
                ),
                const SizedBox(height: AppSpacing.lg),
              ] else ...[
                ClipRRect(
                  borderRadius: AppRadii.card,
                  child: Image.memory(
                    _selectedImage!.bytes,
                    height: 220,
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
              const SizedBox(height: AppSpacing.xs),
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
