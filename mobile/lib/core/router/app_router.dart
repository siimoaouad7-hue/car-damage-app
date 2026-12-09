import 'package:go_router/go_router.dart';
import '../../features/credits/presentation/pages/credits_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/verify_email_page.dart';
import '../../features/capture/presentation/pages/scanner_page.dart';
import '../../features/garages/domain/entities/garage.dart';
import '../../features/garages/presentation/pages/garage_detail_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/onboarding/presentation/pages/welcome_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../auth/auth_session.dart';

/// Chemins de navigation (un seul endroit pour les écrire).
abstract final class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  // Ouvert à tous : connecté (photo rendue à l'accueil) ou invité (« Essayer sans compte »).
  static const scan = '/scan';
  // Fiche garage : le garage est passé en `extra` (sans lui, retour à l'accueil).
  static const garage = '/garage';
  // Après l'inscription par e-mail ; ?email=… affiche l'adresse.
  static const verifyEmail = '/verify-email';
  static const credits = '/credits';
}

/// Construit le routeur. Il se met à jour à chaque changement de [session]
/// (connexion, déconnexion, e-mail confirmé).
GoRouter createAppRouter(AuthSession session) {
  const publicRoutes = {
    AppRoutes.splash, AppRoutes.welcome, AppRoutes.login, AppRoutes.register, AppRoutes.verifyEmail,
  };
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: session,
    redirect: (context, state) {
      final loggedIn = session.isSignedIn;
      if (state.matchedLocation == AppRoutes.scan) return null;
      final isPublic = publicRoutes.contains(state.matchedLocation);
      if (!loggedIn && !isPublic) return AppRoutes.splash;
      if (loggedIn && isPublic) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const SplashPage()),
      GoRoute(path: AppRoutes.welcome, builder: (_, __) => const WelcomePage()),
      GoRoute(path: AppRoutes.credits, builder: (_, __) => const CreditsPage()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginPage()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterPage()),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (_, s) => VerifyEmailPage(email: s.uri.queryParameters['email'] ?? ''),
      ),
      GoRoute(path: AppRoutes.home, builder: (_, __) => const HomePage()),
      GoRoute(path: AppRoutes.scan, builder: (_, __) => const ScannerPage()),
      GoRoute(
        path: AppRoutes.garage,
        redirect: (_, s) => s.extra is Garage ? null : AppRoutes.home,
        builder: (_, s) => GarageDetailPage(garage: s.extra! as Garage),
      ),
    ],
  );
}
