import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';

/// « Continuer avec Google » (bouton blanc de la charte, sous le bouton principal).
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key});

  @override
  Widget build(BuildContext context) => MsButton(
        label: AppLocalizations.of(context)!.authContinueWithGoogle,
        tone: MsButtonTone.white,
        onTap: () => context.read<AuthBloc>().add(GoogleSignInRequested()),
      );
}
