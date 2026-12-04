import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../di/injection.dart';
import '../pages/home_page.dart';
import '../services/storage_service.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) async {
    final token = await getIt<StorageService>().getToken();
    final authRoutes = ['/splash', '/login', '/register'];
    final goingToAuth = authRoutes.contains(state.matchedLocation);
    if (token == null && !goingToAuth) return '/splash';
    if (token != null && goingToAuth) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/splash',   builder: (_, __) => const SplashPage()),
    GoRoute(path: '/login',    builder: (_, __) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
    GoRoute(path: '/home',     builder: (_, __) => const HomePage()),
  ],
);
