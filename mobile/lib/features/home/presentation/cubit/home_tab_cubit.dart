import 'package:flutter_bloc/flutter_bloc.dart';

/// Onglets de l'intérieur de l'app.
enum HomeTab { home, scans, garages, assistant }

/// Onglet affiché. Permet à un écran d'en ouvrir un autre (ex. « Demander
/// conseil à l'expert » ouvre le chat) sans connaître la page d'accueil.
class HomeTabCubit extends Cubit<HomeTab> {
  HomeTabCubit() : super(HomeTab.home);

  void select(HomeTab tab) => emit(tab);
}
