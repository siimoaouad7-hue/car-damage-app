import 'package:car_damage_app/l10n/app_localizations.dart';
import 'failures.dart';

/// Traduit une [Failure] en message lisible, dans la langue de l'utilisateur.
extension FailureMessage on Failure {
  String message(AppLocalizations l) => switch (this) {
        NetworkFailure() => l.errorNetwork,
        InvalidCredentialsFailure() => l.errorInvalidCredentials,
        SessionExpiredFailure() => l.errorSessionExpired,
        ConflictFailure() => l.errorEmailTaken,
        ValidationFailure() => l.errorValidation,
        NotFoundFailure() => l.errorNotFound,
        LimitReachedFailure() => l.errorLimitReached,
        TooManyAttemptsFailure() => l.errorTooManyAttempts,
        RecentLoginRequiredFailure() => l.errorRecentLogin,
        ServerFailure() => l.errorServer,
        UnknownFailure() => l.errorUnknown,
      };
}
