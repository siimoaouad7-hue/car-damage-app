import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';
import '../../domain/usecases/register_user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Bloc d'authentification unique de l'app (fourni dans main.dart).
/// Il ne dépend que des use cases : ni Dio, ni stockage, ni Firebase.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LoginUser loginUser,
    required RegisterUser registerUser,
    required LogoutUser logoutUser,
    required GetCurrentUser getCurrentUser,
  })  : _login = loginUser,
        _register = registerUser,
        _logout = logoutUser,
        _currentUser = getCurrentUser,
        super(const AuthInitial()) {
    on<LoginRequested>((e, emit) => _run(emit, () =>
        _login(email: e.email, password: e.password)));
    on<RegisterRequested>((e, emit) => _run(emit, () =>
        _register(email: e.email, password: e.password, fullName: e.fullName)));
    on<AuthStarted>((_, emit) async {
      final user = await _currentUser();
      if (user != null) emit(AuthSuccess(user));
    });
    on<LogoutRequested>((_, emit) async {
      await _logout();
      emit(const AuthInitial());
    });
  }

  final LoginUser _login;
  final RegisterUser _register;
  final LogoutUser _logout;
  final GetCurrentUser _currentUser;

  Future<void> _run(Emitter<AuthState> emit, Future<AuthUser> Function() action) async {
    emit(const AuthLoading());
    try {
      emit(AuthSuccess(await action()));
    } on Failure catch (f) {
      emit(AuthFailure(f));
    } catch (_) {
      emit(const AuthFailure(UnknownFailure()));
    }
  }
}
