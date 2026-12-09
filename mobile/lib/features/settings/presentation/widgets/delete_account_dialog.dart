import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/error/failure_message.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

/// Confirmation de la suppression définitive du compte (loi 09-08, stores).
Future<void> showDeleteAccountDialog(BuildContext context) {
  final auth = context.read<AuthBloc>();
  return showDialog<void>(
    context: context,
    builder: (_) => BlocProvider.value(value: auth, child: const _DeleteAccountDialog()),
  );
}

class _DeleteAccountDialog extends StatelessWidget {
  const _DeleteAccountDialog();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: MsColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MsSize.radiusLg)),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthInitial) Navigator.of(context).pop(); // compte effacé
        },
        builder: (context, state) => Padding(
          padding: const EdgeInsets.all(MsSize.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.deleteAccountTitle, style: MsText.title(context)),
              const SizedBox(height: MsSize.md),
              Text(l.deleteAccountBody, style: MsText.body(context)),
              if (state is AuthFailure) ...[
                const SizedBox(height: MsSize.md),
                Text(state.failure.message(l), style: MsText.body(context, color: MsColors.damage)),
              ],
              const SizedBox(height: MsSize.xl),
              MsButton(
                label: l.deleteAccountConfirm,
                loading: state is AuthLoading,
                onTap: () => context.read<AuthBloc>().add(AccountDeletionRequested()),
              ),
              const SizedBox(height: MsSize.sm),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l.actionCancel, style: MsText.label(context)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
