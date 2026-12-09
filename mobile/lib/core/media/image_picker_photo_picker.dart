import 'package:image_picker/image_picker.dart';
import 'photo_picker.dart';

/// Implémentation image_picker de [PhotoPicker] (mobile et web).
class ImagePickerPhotoPicker implements PhotoPicker {
  const ImagePickerPhotoPicker(this._picker);
  final ImagePicker _picker;

  static const _quality = 85;
  // Une photo de 12 à 50 Mpx dépasse souvent 10 Mo (refusée par le serveur) et part
  // lentement en 4G ; le modèle travaille en 640 px, 2048 garde une bonne marge.
  static const _maxSide = 2048.0;

  @override
  Future<PickedPhoto?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: _quality,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
    );
    if (file == null) return null;
    return PickedPhoto(bytes: await file.readAsBytes(), filename: file.name);
  }
}
