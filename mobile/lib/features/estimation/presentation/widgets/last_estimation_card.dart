import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_durations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/app_interior_text.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../../core/format/money_format.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../../../history/presentation/widgets/history_detail_sheet.dart';

/// Rappel de la dernière expertise (si elle existe) ; ouvre son détail.
class LastEstimationCard extends StatelessWidget {
  const LastEstimationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final m = AppInteriorColors.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        if (state is! HistoryLoaded || state.items.isEmpty) return const SizedBox.shrink();
        final last = state.items.first;
        final date = last.createdAt;
        return RiseIn(
          delay: AppInteriorDurations.stagger * 5,
          child: Pressable(
            onTap: () => showHistoryDetail(context, last),
            child: InteriorCard(
              child: Row(
                children: [
                  InteriorBadge(
                    tint: m.moderateTint,
                    child: Icon(Icons.receipt_long_outlined, color: m.moderateInk, size: AppIconSize.md),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          last.lines.isEmpty ? l.historyPartsCount(0) : last.lines.first.nameFor(lang),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppInteriorText.item(context),
                        ),
                        if (date != null)
                          Text(l.homeLastEstimation(formatShortDate(context, date)),
                              style: AppInteriorText.caption(context)),
                      ],
                    ),
                  ),
                  Text(formatMad(context, last.totalNew), style: AppInteriorText.price(context)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
