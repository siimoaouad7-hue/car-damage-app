/// Origine d'une photo.
enum PhotoSource { camera, gallery }

/// Photo choisie par l'utilisateur (octets + nom de fichier).
class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.filename});
  final List<int> bytes;
  final String filename;
}

/// Accès caméra / galerie. Les écrans dépendent de cette interface,
/// pas d'image_picker (testable, remplaçable).
abstract interface class PhotoPicker {
  /// Retourne null si l'utilisateur annule.
  Future<PickedPhoto?> pick(PhotoSource source);
}
