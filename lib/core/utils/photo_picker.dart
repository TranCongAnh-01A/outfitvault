import 'package:image_picker/image_picker.dart';

/// Picks one image and returns a readable file path, or null when cancelled.
/// Abstract so tests can replace the system picker.
abstract class PhotoPicker {
  Future<String?> pickImage();
}

class SystemPhotoPicker implements PhotoPicker {
  final _picker = ImagePicker();

  @override
  Future<String?> pickImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    return file?.path;
  }
}
