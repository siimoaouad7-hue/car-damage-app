import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/format/money_format.dart';
import '../../../history/presentation/cubit/history_cubit.dart';

/// Rappel de la dernière estimation en haut du chat (rien si aucune).
/// shortcut: affichage seul ; l'envoyer à l'assistant (estimationContext) = Phase 5, à concevoir avec EGM.
class EstimationReminder extends StatelessWidget {
  const EstimationReminder({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final state = context.watch<HistoryCubit>().state;
    if (state is! HistoryLoaded || state.items.isEmpty) return const SizedBox.shrink();
    final last = state.items.first;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: MsSize.screenPadding),
      padding: const EdgeInsets.all(MsSize.md),
      decoration: BoxDecoration(
        color: MsColors.card,
        borderRadius: BorderRadius.circular(MsSize.radiusSm),
        border: Border.all(color: MsColors.border),
      ),
      child: Row(children: [
        const SizedBox.square(
          dimension: MsSize.avatar,
          child: GoldCorners(
            color: MsColors.goldDark,
            length: MsSize.cornerLengthSm,
            child: Icon(Icons.receipt_long_outlined, color: MsColors.goldDark, size: MsSize.icon),
          ),
        ),
        const SizedBox(width: MsSize.md),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.chatLastEstimation, style: MsText.caption(context)),
            Text(
              last.lines.map((x) => x.nameFor(lang)).join(l.listSeparator),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MsText.label(context, color: MsColors.black),
            ),
          ]),
        ),
        const SizedBox(width: MsSize.sm),
        Text(formatMad(context, last.totalNew), style: MsText.subtitle(context)),
      ]),
    );
  }
}
