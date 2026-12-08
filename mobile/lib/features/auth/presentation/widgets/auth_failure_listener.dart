import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/app_snackbar.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/error/failures.dart';
import '../../domain/validation/auth_field_error.dart';
import 'auth_field_error_text.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

/// Réagit aux résultats d'authentification : succès → accueil connecté,
/// e-mail à confirmer → écran de vérification, lien envoyé → confirmation,
/// échec → message traduit (jamais le texte brut du serveur).
class AuthResultListener extends StatelessWidget {
  const AuthResultListener({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        final l = AppLocalizations.of(ctx)!;
        if (state is AuthSuccess) ctx.go(AppRoutes.home);
        if (state is AuthNeedsVerification) {
          ctx.go(Uri(path: AppRoutes.verifyEmail, queryParameters: {'email': state.email}).toString());
        }
        if (state is AuthLinkSent) {
          showAppInfo(ctx, state.email.isEmpty ? l.verifyResent : l.loginForgotSent(state.email));
        }
        if (state is AuthFailure) {
          showAppError(ctx, _message(state.failure, l));
        }
      },
      child: child,
    );
  }

  /// Refus 422 du serveur : on affiche la règle précise du premier champ
  /// en cause (mêmes codes que les validateurs de l'app), sinon le message
  /// générique.
  static String _message(Failure f, AppLocalizations l) {
    if (f is ValidationFailure) {
      for (final code in f.codes) {
        final e = AuthFieldError.fromCode(code);
        if (e != null) return e.message(l);
      }
    }
    return f.message(l);
  }
}
