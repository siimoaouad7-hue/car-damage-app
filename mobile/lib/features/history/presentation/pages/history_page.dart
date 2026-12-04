import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/widgets/widgets.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_message.dart';
import '../cubit/history_cubit.dart';
import '../widgets/history_tile.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<HistoryCubit>()..load(),
        child: const _HistoryView(),
      );
}

class _HistoryView extends StatelessWidget {
  const _HistoryView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<HistoryCubit>();
    return AppPageScaffold(
      title: l.historyTitle,
      subtitle: l.historySubtitle,
      actions: [
        AppIconButton(
          icon: Icons.refresh_rounded,
          semanticLabel: l.actionRefresh,
          onTap: cubit.load,
        ),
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
            ),
          HistoryLoaded(:final items) => RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xxxl),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) => HistoryTile(estimation: items[i]),
              ),
            ),
        },
      ),
    );
  }
}
