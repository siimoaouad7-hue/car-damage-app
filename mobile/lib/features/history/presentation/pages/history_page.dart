import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/error/failure_message.dart';
import '../../../home/presentation/cubit/home_tab_cubit.dart';
import '../cubit/history_cubit.dart';
import '../widgets/history_tile.dart';

/// Onglet « Mes scans » : estimations passées. Le HistoryCubit est fourni
/// par l'accueil connecté.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<HistoryCubit>();
    return SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
              MsSize.screenPadding, MsSize.screenPadding, MsSize.sm, MsSize.lg),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.navScans, style: MsText.display(context)),
                Text(l.historySubtitle, style: MsText.body(context)),
              ]),
            ),
            IconButton(
              tooltip: l.actionRefresh,
              onPressed: cubit.load,
              icon: const Icon(Icons.refresh_rounded, color: MsColors.black),
            ),
          ]),
        ),
        Expanded(
          child: BlocBuilder<HistoryCubit, HistoryState>(
            builder: (context, state) => switch (state) {
              HistoryLoading() => const AppStateMessage.loading(),
              HistoryError(:final failure) => AppStateMessage(
                  icon: Icons.cloud_off_rounded,
                  message: failure.message(l),
                  actionLabel: l.actionRetry,
                  onAction: cubit.load,
                ),
              HistoryLoaded(:final items) when items.isEmpty => AppStateMessage(
                  icon: Icons.document_scanner_outlined,
                  message: l.historyEmpty,
                  actionLabel: l.estimationTakePhoto,
                  onAction: () => context.read<HomeTabCubit>().select(HomeTab.home),
                ),
              HistoryLoaded(:final items) => RefreshIndicator(
                  color: MsColors.goldDark,
                  onRefresh: cubit.load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                        MsSize.screenPadding, 0, MsSize.screenPadding, MsSize.screenPadding),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: MsSize.sm),
                    itemBuilder: (_, i) => HistoryTile(estimation: items[i]),
                  ),
                ),
            },
          ),
        ),
      ]),
    );
  }
}
