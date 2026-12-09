/// Erreurs métier typées, indépendantes de Dio, Flutter ou du serveur.
///
/// Les couches data traduisent leurs exceptions techniques en [Failure] ;
/// la présentation traduit chaque [Failure] en message localisé
/// (voir failure_message.dart). Aucun texte brut du serveur n'atteint l'écran.
sealed class Failure implements Exception {
  const Failure();
}

/// Pas de réseau, serveur injoignable ou délai dépassé.
class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// Email ou mot de passe incorrect.
class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure();
}

/// Jeton absent, invalide ou expiré.
class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure();
}

/// Ressource déjà existante (ex. email déjà utilisé).
class ConflictFailure extends Failure {
  const ConflictFailure();
}

/// Données refusées par le serveur (format invalide).
/// [codes] : codes d'erreur par champ renvoyés dans la réponse 422
/// (ex. « email_invalid »), dans l'ordre des champs ; vide si inconnus.
class ValidationFailure extends Failure {
  const ValidationFailure([this.codes = const []]);
  final List<String> codes;
}

/// Ressource introuvable.
class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// Trop d'essais de connexion : Firebase bloque un moment.
class TooManyAttemptsFailure extends Failure {
  const TooManyAttemptsFailure();
}

/// Plafond atteint (ex. messages à l'assistant pour aujourd'hui).
class LimitReachedFailure extends Failure {
  const LimitReachedFailure();
}

/// Action sensible (suppression du compte) : Firebase exige une connexion récente.
class RecentLoginRequiredFailure extends Failure {
  const RecentLoginRequiredFailure();
}

/// Erreur interne du serveur.
class ServerFailure extends Failure {
  const ServerFailure();
}

/// Tout le reste.
class UnknownFailure extends Failure {
  const UnknownFailure();
}
