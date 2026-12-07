import 'package:flutter/widgets.dart';
import 'photo_picker.dart';

/// Caméra en direct du scanner. Les écrans dépendent de cette interface,
/// pas du package camera (testable, remplaçable). Une instance par écran.
abstract interface class LiveCamera {
  /// Ouvre la caméra arrière. Lève une exception si aucune caméra n'est
  /// disponible ou si l'accès est refusé.
  Future<void> start();

  /// Aperçu en direct (après [start]).
  Widget preview();

  /// Luminosité moyenne de l'image, de 0 (noir) à 1 (blanc).
  /// null si la plateforme ne permet pas de la mesurer (web).
  Stream<double>? get light;

  Future<PickedPhoto> capture();

  Future<void> dispose();
}
