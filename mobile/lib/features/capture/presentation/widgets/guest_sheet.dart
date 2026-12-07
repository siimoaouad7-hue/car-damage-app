import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/router/app_router.dart';

/// Mode « Essayer sans compte » : photo prise, un compte est demandé
/// avant l'analyse.
Future<void> showGuestSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: MsColors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(MsSize.radiusLg)),
      ),
      builder: (sheet) {
        final l = AppLocalizations.of(sheet)!;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(MsSize.screenPadding),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.guestSheetTitle, style: MsText.title(sheet, color: MsColors.white)),
              const SizedBox(height: MsSize.sm),
              Text(l.guestNotice, style: MsText.body(sheet, color: MsColors.onDarkSecondary)),
              const SizedBox(height: MsSize.xl),
              MsButton(
                label: l.welcomeCreateAccount,
                tone: MsButtonTone.gold,
                onTap: () => context.go(AppRoutes.register),
              ),
              const SizedBox(height: MsSize.sm),
              MsButton(label: l.welcomeLogin, tone: MsButtonTone.white, onTap: () => context.go(AppRoutes.login)),
            ]),
          ),
        );
      },
    );
