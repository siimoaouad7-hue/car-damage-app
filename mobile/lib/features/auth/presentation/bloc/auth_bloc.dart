import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../data/datasources/auth_remote.dart';
import '../../../../core/services/storage_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRemoteDatasource _datasource;
  final StorageService _storage;

  AuthBloc({required AuthRemoteDatasource datasource, required StorageService storage})
      : _datasource = datasource,
        _storage = storage,
        super(AuthInitial()) {
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<LogoutRequested>(_onLogout);
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final token = await _datasource.login(event.email, event.password);
      await _storage.saveToken(token.accessToken);
      await _storage.saveUserId(token.userId);
      await _storage.saveUserName(token.fullName);
      emit(AuthSuccess(userId: token.userId, fullName: token.fullName, email: token.email));
    } on DioException catch (e) {
      emit(AuthFailure(_parseError(e)));
    } catch (_) {
      emit(AuthFailure('Erreur de connexion. Vérifiez le serveur.'));
    }
  }

  Future<void> _onRegister(RegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final token = await _datasource.register(event.email, event.password, event.fullName);
      await _storage.saveToken(token.accessToken);
      await _storage.saveUserId(token.userId);
      await _storage.saveUserName(token.fullName);
      emit(AuthSuccess(userId: token.userId, fullName: token.fullName, email: token.email));
    } on DioException catch (e) {
      emit(AuthFailure(_parseError(e)));
    } catch (_) {
      emit(AuthFailure("Erreur d'inscription. Vérifiez le serveur."));
    }
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    await _storage.clear();
    emit(AuthInitial());
  }

  String _parseError(DioException e) {
    if (e.response?.data is Map) {
      return (e.response!.data as Map)['detail']?.toString() ?? 'Erreur inconnue';
    }
    return e.message ?? 'Erreur réseau';
  }
}
