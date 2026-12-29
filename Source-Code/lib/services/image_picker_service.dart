import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Result of picking a plant photo from camera or gallery.
class PickedPlantImage {
  const PickedPlantImage({
    required this.name,
    required this.bytes,
  });

  final String name;
  final Uint8List bytes;
}

/// Abstracts [ImagePicker] for camera and gallery selection across Android & Web.
class PlantImagePickerService {
  PlantImagePickerService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PickedPlantImage?> pickFromCamera() => _pick(.camera);

  Future<PickedPlantImage?> pickFromGallery() => _pick(.gallery);

  Future<PickedPlantImage?> _pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1280,
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return PickedPlantImage(name: file.name, bytes: bytes);
  }
}
