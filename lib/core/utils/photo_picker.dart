import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';

/// Picks one image and returns a readable file path, or null when cancelled.
/// Abstract so tests can replace the system picker.
abstract class PhotoPicker {
  Future<String?> pickImage();
}

/// PH-08: image_picker's default on Android is `ACTION_GET_CONTENT`, which
/// some phones (HyperOS) answer with a multi-select gallery that needs
/// "Xong". The system Photo Picker in single mode returns on the first tap
/// (older Android versions get its own fallback). The app is Android-only.
class SystemPhotoPicker implements PhotoPicker {
  final _android = ImagePickerAndroid()..useAndroidPhotoPicker = true;

  @override
  Future<String?> pickImage() async {
    final file = await _android.getImageFromSource(source: ImageSource.gallery);
    return file?.path;
  }
}
