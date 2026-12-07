import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';

/// Chat vide : invitation + questions toutes prêtes, à contour or.
class ChatSuggestions extends StatelessWidget {
  const ChatSuggestions({super.key, required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final questions = [l.chatSuggest1, l.chatSuggest2, l.chatSuggest3];
    return ListView(padding: const EdgeInsets.all(MsSize.screenPadding), children: [
      MsCascade(children: [
        Text(l.chatEmpty, style: MsText.body(context)),
        const SizedBox(height: MsSize.lg),
        for (final q in questions)
          Padding(
            padding: const EdgeInsets.only(bottom: MsSize.sm),
            child: Material(
              color: MsColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(MsSize.pill),
                side: const BorderSide(color: MsColors.gold),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onPick(q),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: MsSize.lg, vertical: MsSize.md),
                  child: Row(children: [
                    Expanded(child: Text(q, style: MsText.label(context, color: MsColors.black))),
                    // arrow_forward a matchTextDirection : il se retourne en arabe.
                    const Icon(Icons.arrow_forward_rounded, color: MsColors.goldDark, size: MsSize.lg),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    ]);
  }
}
