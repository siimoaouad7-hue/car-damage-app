import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import 'delete_account_dialog.dart';

/// Réglages rapides (pastille du profil) : langue, déconnexion, suppression du compte.
Future<void> showSettingsSheet(BuildContext context) {
  final settings = context.read<SettingsCubit>();
  final auth = context.read<AuthBloc>();
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: MsColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(MsSize.radiusLg)),
    ),
    builder: (_) => BlocProvider.value(
      value: settings,
      child: _SettingsBody(
        onLogout: () => auth.add(LogoutRequested()),
        onDeleteAccount: () => showDeleteAccountDialog(context),
      ),
    ),
  );
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody({required this.onLogout, required this.onDeleteAccount});
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<SettingsCubit>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(MsSize.screenPadding),
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, s) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.settingsTitle, style: MsText.title(context)),
              const SizedBox(height: MsSize.lg),
              Text(l.menuLanguage, style: MsText.label(context)),
              const SizedBox(height: MsSize.sm),
              Wrap(spacing: MsSize.sm, runSpacing: MsSize.sm, children: [
                for (final (code, label) in [('fr', l.langFrench), ('ar', l.langArabic), ('en', l.langEnglish)])
                  ChoiceChip(
                    label: Text(label),
                    selected: s.locale.languageCode == code,
                    showCheckmark: false,
                    selectedColor: MsColors.black,
                    backgroundColor: MsColors.card,
                    side: const BorderSide(color: MsColors.border),
                    shape: const StadiumBorder(),
                    labelStyle: MsText.label(context,
                        color: s.locale.languageCode == code ? MsColors.white : MsColors.black),
                    onSelected: (_) => cubit.setLocale(Locale(code)),
                  ),
              ]),
              const SizedBox(height: MsSize.xl),
              MsButton(
                label: l.actionLogout,
                icon: Icons.logout_rounded,
                tone: MsButtonTone.white,
                onTap: () {
                  Navigator.of(context).pop();
                  onLogout();
                },
              ),
              const SizedBox(height: MsSize.sm),
              TextButton(
                onPressed: () {
                  final router = GoRouter.of(context); // avant de fermer la feuille
                  Navigator.of(context).pop();
                  router.push(AppRoutes.credits);
                },
                child: Text(l.settingsCredits, style: MsText.label(context, color: MsColors.black)),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onDeleteAccount();
                },
                child: Text(l.settingsDeleteAccount, style: MsText.label(context, color: MsColors.damage)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
