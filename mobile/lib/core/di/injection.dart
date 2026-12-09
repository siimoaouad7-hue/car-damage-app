import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';
import '../links/external_links.dart';
import '../links/url_launcher_external_links.dart';
import '../media/camera_live_camera.dart';
import '../media/live_camera.dart';
import '../media/image_picker_photo_picker.dart';
import '../media/pending_photo.dart';
import '../media/photo_picker.dart';
import '../network/api_client.dart';
import '../network/dio_api_client.dart';
import '../router/app_router.dart';
import '../auth/auth_session.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/firebase_auth_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/delete_account.dart';
import '../../features/auth/domain/usecases/email_verification.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/login_user.dart';
import '../../features/auth/domain/usecases/logout_user.dart';
import '../../features/auth/domain/usecases/register_user.dart';
import '../../features/auth/domain/usecases/send_password_reset.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/validation/password_strength.dart';
import '../../features/auth/presentation/cubit/register_form_cubit.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/chat/data/datasources/chat_remote_data_source.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/send_chat_message.dart';
import '../../features/chat/presentation/cubit/chat_cubit.dart';
import '../../features/estimation/data/datasources/estimation_remote_data_source.dart';
import '../../features/estimation/data/repositories/estimation_repository_impl.dart';
import '../../features/estimation/domain/repositories/estimation_repository.dart';
import '../../features/estimation/domain/usecases/analyze_damage.dart';
import '../../features/estimation/domain/usecases/get_my_estimations.dart';
import '../../features/estimation/domain/usecases/report_estimation_error.dart';
import '../../features/estimation/presentation/cubit/report_error_cubit.dart';
import '../../features/estimation/presentation/bloc/estimation_bloc.dart';
import '../../features/garages/data/repositories/sample_garage_repository.dart';
import '../../features/garages/domain/repositories/garage_repository.dart';
import '../../features/garages/domain/usecases/get_nearby_garages.dart';
import '../../features/garages/presentation/cubit/garages_cubit.dart';
import '../../features/history/presentation/cubit/history_cubit.dart';
import '../../features/home/presentation/cubit/home_tab_cubit.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

final getIt = GetIt.instance;

/// Seul endroit où l'on instancie les services (composition root).
/// Chaque classe reçoit ses dépendances par constructeur ; elle ne dépend
/// que d'interfaces (AuthSession, ApiClient, *Repository).
Future<void> setupInjection() async {
  // ── Infrastructure ────────────────────────────────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  getIt
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<FirebaseAuthDataSource>(FirebaseAuthDataSourceImpl(FirebaseAuth.instance))
    ..registerSingleton<AuthSession>(getIt<FirebaseAuthDataSource>())
    ..registerLazySingleton<ApiClient>(() => DioApiClient(
          dio: Dio(BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: ApiConstants.connectTimeout,
            receiveTimeout: ApiConstants.receiveTimeout,
            headers: {'Content-Type': 'application/json'},
          )),
          session: getIt<AuthSession>(),
        ))
    ..registerLazySingleton<PhotoPicker>(() => ImagePickerPhotoPicker(ImagePicker()))
    ..registerLazySingleton<PendingPhoto>(PendingPhoto.new)
    ..registerFactory<LiveCamera>(CameraLiveCamera.new)
    ..registerLazySingleton<ExternalLinks>(() => const UrlLauncherExternalLinks())
    ..registerLazySingleton<GoRouter>(() => createAppRouter(getIt<AuthSession>()));

  // ── Paramètres ────────────────────────────────────────────────────────────
  getIt
    ..registerLazySingleton<SettingsRepository>(
        () => SettingsRepositoryImpl(getIt<SharedPreferences>()))
    ..registerFactory<SettingsCubit>(() => SettingsCubit(getIt<SettingsRepository>()));

  // ── Authentification ──────────────────────────────────────────────────────
  getIt
    ..registerLazySingleton<AuthRemoteDataSource>(
        () => AuthRemoteDataSourceImpl(getIt<ApiClient>()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(
          firebase: getIt<FirebaseAuthDataSource>(),
          remote: getIt<AuthRemoteDataSource>(),
        ))
    ..registerLazySingleton(() => LoginUser(getIt<AuthRepository>()))
    ..registerLazySingleton(() => RegisterUser(getIt<AuthRepository>()))
    ..registerLazySingleton(() => LogoutUser(getIt<AuthRepository>()))
    ..registerLazySingleton(() => GetCurrentUser(getIt<AuthRepository>()))
    ..registerLazySingleton(() => SignInWithGoogle(getIt<AuthRepository>()))
    ..registerLazySingleton(() => SendPasswordReset(getIt<AuthRepository>()))
    ..registerLazySingleton(() => EmailVerification(getIt<AuthRepository>()))
    ..registerLazySingleton(() => DeleteAccount(getIt<AuthRepository>()))
    ..registerLazySingleton<PasswordStrengthEvaluator>(() => const PasswordStrengthEvaluator())
    ..registerFactory<RegisterFormCubit>(() => RegisterFormCubit(getIt<PasswordStrengthEvaluator>()))
    ..registerFactory<AuthBloc>(() => AuthBloc(
          loginUser: getIt<LoginUser>(),
          registerUser: getIt<RegisterUser>(),
          logoutUser: getIt<LogoutUser>(),
          getCurrentUser: getIt<GetCurrentUser>(),
          signInWithGoogle: getIt<SignInWithGoogle>(),
          sendPasswordReset: getIt<SendPasswordReset>(),
          emailVerification: getIt<EmailVerification>(),
          deleteAccount: getIt<DeleteAccount>(),
        ));

  // ── Estimation + historique ───────────────────────────────────────────────
  getIt
    ..registerLazySingleton<EstimationRemoteDataSource>(
        () => EstimationRemoteDataSourceImpl(getIt<ApiClient>()))
    ..registerLazySingleton<EstimationRepository>(
        () => EstimationRepositoryImpl(getIt<EstimationRemoteDataSource>()))
    ..registerLazySingleton(() => AnalyzeDamage(getIt<EstimationRepository>()))
    ..registerLazySingleton(() => GetMyEstimations(getIt<EstimationRepository>()))
    ..registerLazySingleton(() => ReportEstimationError(getIt<EstimationRepository>()))
    ..registerFactory<ReportErrorCubit>(() => ReportErrorCubit(getIt<ReportEstimationError>()))
    ..registerFactory<EstimationBloc>(
        () => EstimationBloc(analyzeDamage: getIt<AnalyzeDamage>()))
    ..registerFactory<HistoryCubit>(() => HistoryCubit(getIt<GetMyEstimations>()))
    ..registerFactory<HomeTabCubit>(HomeTabCubit.new);

  // ── Garagistes (exemples fictifs tant que le serveur n'en fournit pas) ─────
  getIt
    ..registerLazySingleton<GarageRepository>(() => const SampleGarageRepository())
    ..registerLazySingleton(() => GetNearbyGarages(getIt<GarageRepository>()))
    ..registerFactory<GaragesCubit>(() => GaragesCubit(getIt<GetNearbyGarages>()));

  // ── Assistant (chat) ──────────────────────────────────────────────────────
  getIt
    ..registerLazySingleton<ChatRemoteDataSource>(
        () => ChatRemoteDataSourceImpl(getIt<ApiClient>()))
    ..registerLazySingleton<ChatRepository>(
        () => ChatRepositoryImpl(getIt<ChatRemoteDataSource>()))
    ..registerLazySingleton(() => SendChatMessage(getIt<ChatRepository>()))
    ..registerFactory<ChatCubit>(() => ChatCubit(getIt<SendChatMessage>()));
}
