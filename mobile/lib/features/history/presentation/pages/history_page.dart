import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/error/failure_message.dart';
import '../../../home/presentation/cubit/home_tab_cubit.dart';
import '../cubit/history_cubit.dart';
import '../widgets/history_tile.dart';

/// Historique des estimations. Le HistoryCubit est fourni par l'accueil
/// connecté (partagé avec la carte « dernière expertise »).
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<HistoryCubit>();
    return InteriorScaffold(
      title: l.historyTitle,
      subtitle: l.historySubtitle,
      actions: [
        InteriorIconButton(icon: Icons.refresh_rounded, semanticLabel: l.actionRefresh, onTap: cubit.load),
      ],
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) => switch (state) {
          HistoryLoading() => const AppStateMessage.loading(),
          HistoryError(:final failure) => AppStateMessage(
              icon: Icons.cloud_off_rounded,
              message: failure.message(l),
              actionLabel: l.actionRetry,
              onAction: cubit.load,
            ),
          HistoryLoaded(:final items) when items.isEmpty => AppStateMessage(
              icon: Icons.history_rounded,
              message: l.historyEmpty,
              actionLabel: l.estimationTakePhoto,
              onAction: () => context.read<HomeTabCubit>().select(HomeTab.estimation),
            ),
          HistoryLoaded(:final items) => RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView.separated(
                padding: const EdgeInsetsDirectional.fromSTEB(AppInteriorLayout.pagePadding, AppSpacing.xs,
                    AppInteriorLayout.pagePadding, AppSpacing.xxxl),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppInteriorLayout.gapSm),
                itemBuilder: (_, i) => RiseIn.indexed(i.clamp(0, 8), child: HistoryTile(estimation: items[i])),
              ),
            ),
        },
      ),
    );
  }
}
