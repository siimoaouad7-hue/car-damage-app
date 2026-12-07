import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/widgets/ms/ms.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../../estimation/presentation/pages/estimation_page.dart';
import '../../../garages/presentation/cubit/garages_cubit.dart';
import '../../../garages/presentation/pages/garages_page.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../../../history/presentation/pages/history_page.dart';
import '../cubit/home_tab_cubit.dart';
import '../widgets/home_nav_bar.dart';

/// Intérieur de l'app : 4 onglets (Accueil, Mes scans, Garagistes,
/// Assistant). Historique et garagistes sont partagés entre les onglets.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => getIt<HomeTabCubit>()),
          BlocProvider(create: (_) => getIt<HistoryCubit>()..load()),
          BlocProvider(create: (_) => getIt<GaragesCubit>()..load()),
        ],
        child: const _HomeView(),
      );
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  static const _pages = [EstimationPage(), HistoryPage(), GaragesPage(), ChatPage()];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tab = context.watch<HomeTabCubit>().state;
    return BlocListener<AuthBloc, AuthState>(
      // Après déconnexion, retour à l'intro.
      listenWhen: (_, s) => s is AuthInitial,
      listener: (ctx, _) => ctx.go(AppRoutes.splash),
      child: Scaffold(
        backgroundColor: MsColors.background,
        body: IndexedStack(index: tab.index, children: _pages),
        bottomNavigationBar: HomeNavBar(
          index: tab.index,
          onSelected: (i) => context.read<HomeTabCubit>().select(HomeTab.values[i]),
          items: [
            (Icons.home_outlined, l.navHome),
            (Icons.document_scanner_outlined, l.navScans),
            (Icons.build_outlined, l.navGarages),
            (Icons.forum_outlined, l.navAssistant),
          ],
        ),
      ),
    );
  }
}
