import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';

/// Message d'un échec d'analyse : si le serveur a refusé la photo (422),
/// on explique pourquoi (trop lourde, mauvais format, illisible, aucune
/// pièce reconnue) ; sinon, message générique de l'erreur.
String estimationFailureMessage(Failure failure, AppLocalizations l) {
  if (failure is ValidationFailure) {
    for (final code in failure.codes) {
      final text = switch (code) {
        'image_too_large' => l.errorImageTooLarge,
        'image_type' => l.errorImageType,
        'image_unreadable' => l.errorImageUnreadable,
        'no_part_detected' => l.errorNoPartDetected,
        _ => null,
      };
      if (text != null) return text;
    }
  }
  return failure.message(l);
}
