import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:car_damage_app/l10n/app_localizations.dart';
import '../../../../core/design_system/app_interior_colors.dart';
import '../../../../core/design_system/widgets/interior/interior.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../../estimation/presentation/pages/estimation_page.dart';
import '../../../history/presentation/cubit/history_cubit.dart';
import '../../../history/presentation/pages/history_page.dart';
import '../cubit/home_tab_cubit.dart';

/// Intérieur de l'app (style « Majorelle ») : 3 onglets et une barre de
/// navigation flottante. L'historique est partagé : l'accueil y lit la
/// dernière expertise et il se recharge après chaque nouvelle estimation.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => getIt<HomeTabCubit>()),
          BlocProvider(create: (_) => getIt<HistoryCubit>()..load()),
        ],
        child: const InteriorTheme(child: _HomeView()),
      );
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  static const _pages = [EstimationPage(), ChatPage(), HistoryPage()];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tab = context.watch<HomeTabCubit>().state;
    return BlocListener<AuthBloc, AuthState>(
      // Après déconnexion, retour à l'accueil public.
      listenWhen: (_, s) => s is AuthInitial,
      listener: (ctx, _) => ctx.go(AppRoutes.splash),
      child: Scaffold(
        backgroundColor: AppInteriorColors.of(context).canvas,
        body: IndexedStack(index: tab.index, children: _pages),
        bottomNavigationBar: InteriorNavBar(
          index: tab.index,
          onSelected: (i) => context.read<HomeTabCubit>().select(HomeTab.values[i]),
          items: [
            InteriorNavItem(icon: Icons.photo_camera_rounded, label: l.navEstimation),
            InteriorNavItem(icon: Icons.forum_rounded, label: l.navChat),
            InteriorNavItem(icon: Icons.history_rounded, label: l.navHistory),
          ],
        ),
      ),
    );
  }
}
