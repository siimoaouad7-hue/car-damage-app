import 'photo_picker.dart';

/// Photo prise en mode invité, gardée le temps de créer un compte puis
/// analysée dès l'arrivée sur l'accueil connecté.
// shortcut: gardée en mémoire seulement (perdue si l'app est fermée), passer au stockage si besoin.
class PendingPhoto {
  PickedPhoto? _photo;

  void keep(PickedPhoto photo) => _photo = photo;

  /// Rend la photo une seule fois.
  PickedPhoto? take() {
    final p = _photo;
    _photo = null;
    return p;
  }
}
