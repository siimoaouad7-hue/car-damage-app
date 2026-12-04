import 'package:image_picker/image_picker.dart';
import 'photo_picker.dart';

/// Implémentation image_picker de [PhotoPicker] (mobile et web).
class ImagePickerPhotoPicker implements PhotoPicker {
  const ImagePickerPhotoPicker(this._picker);
  final ImagePicker _picker;

  static const _quality = 85;

  @override
  Future<PickedPhoto?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: _quality,
    );
    if (file == null) return null;
    return PickedPhoto(bytes: await file.readAsBytes(), filename: file.name);
  }
}
