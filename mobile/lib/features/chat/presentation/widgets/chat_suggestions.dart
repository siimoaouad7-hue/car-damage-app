import 'package:flutter/material.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';

/// Écran vide du chat : invitation + questions toutes prêtes à toucher.
class ChatSuggestions extends StatelessWidget {
  const ChatSuggestions({super.key, required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    final questions = [l.chatSuggest1, l.chatSuggest2, l.chatSuggest3];
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(AppInteriorLayout.pagePadding, AppSpacing.sm,
          AppInteriorLayout.pagePadding, AppSpacing.xxl),
      children: [
        PopIn(
          child: InteriorCard(
            color: m.hero,
            radius: AppInteriorLayout.heroRadius,
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Text(l.chatEmpty, style: AppInteriorText.body(context, color: m.onHero)),
          ),
        ),
        const SizedBox(height: AppInteriorLayout.gap),
        for (final (i, q) in questions.indexed) ...[
          if (i > 0) const SizedBox(height: AppInteriorLayout.gapSm),
          RiseIn.indexed(i + 2, child: Pressable(
            onTap: () => onPick(q),
            semanticLabel: q,
            child: InteriorCard(
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    Expanded(child: Text(q, style: AppInteriorText.item(context))),
                    const SizedBox(width: AppSpacing.sm),
                    // arrow_forward a matchTextDirection : il se retourne en arabe.
                    Icon(Icons.arrow_forward_rounded, color: m.hero, size: AppIconSize.md),
                  ],
                ),
              ),
            ),
          )),
        ],
      ],
    );
  }
}
