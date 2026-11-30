import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

class PickedCardImage {
  const PickedCardImage({
    required this.path,
    required this.bytes,
    required this.name,
  });
  final String path;
  final Uint8List bytes;
  final String name;
}

class ImagePickerService {
  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  Future<PickedCardImage?> pickFromGallery() => _pick(ImageSource.gallery);
  Future<PickedCardImage?> captureWithCamera() => _pick(ImageSource.camera);

  Future<PickedCardImage?> _pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      imageQuality: 92,
      maxWidth: 2048,
      maxHeight: 2048,
    );
    if (file == null) return null;
    return PickedCardImage(
      path: file.path,
      bytes: await file.readAsBytes(),
      name: file.name,
    );
  }
}
