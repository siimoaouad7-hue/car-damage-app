import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/links/external_links.dart';
import '../../domain/credits.dart';

/// Crédits : auteurs des images d'entraînement (CC BY l'impose), polices,
/// et licences des logiciels libres (page fournie par Flutter).
class CreditsPage extends StatelessWidget {
  const CreditsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final rows = <Widget>[
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: MsBackButton(tooltip: l.actionBack, onTap: () => context.pop()),
      ),
      const SizedBox(height: MsSize.lg),
      Text(l.creditsTitle, style: MsText.display(context)),
      const SizedBox(height: MsSize.sm),
      Text(l.creditsIntro, style: MsText.body(context)),
      const SizedBox(height: MsSize.lg),
      MsButton(
        label: l.creditsSoftware,
        tone: MsButtonTone.white,
        onTap: () => showLicensePage(context: context, applicationName: 'MaScan'),
      ),
      for (final (title, credits) in [
        (l.creditsDatasets, datasetCredits),
        (l.creditsFonts, fontCredits),
        ('${l.creditsPhotos} (${photoCredits.length})', photoCredits),
      ]) ...[
        const SizedBox(height: MsSize.xl),
        Text(title, style: MsText.subtitle(context)),
        const SizedBox(height: MsSize.xs),
        for (final c in credits) _CreditTile(credit: c),
      ],
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(MsSize.screenPadding),
          itemCount: rows.length,
          itemBuilder: (_, i) => rows[i],
        ),
      ),
    );
  }
}

class _CreditTile extends StatelessWidget {
  const _CreditTile({required this.credit});
  final Credit credit;

  @override
  Widget build(BuildContext context) {
    final (name, author, licence, url) = credit;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(name, style: MsText.label(context, color: MsColors.black)),
      subtitle: Text(licence.isEmpty ? author : '$author · $licence', style: MsText.caption(context)),
      trailing: const Icon(Icons.open_in_new_rounded, size: MsSize.icon, color: MsColors.textMuted),
      onTap: () => getIt<ExternalLinks>().openWeb(url),
    );
  }
}
