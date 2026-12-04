import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/app_snackbar.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

/// Réagit aux résultats d'authentification : succès → accueil connecté,
/// échec → message traduit (jamais le texte brut du serveur).
class AuthResultListener extends StatelessWidget {
  const AuthResultListener({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        if (state is AuthSuccess) ctx.go(AppRoutes.home);
        if (state is AuthFailure) {
          showAppError(ctx, state.failure.message(AppLocalizations.of(ctx)!));
        }
      },
      child: child,
    );
  }
}
