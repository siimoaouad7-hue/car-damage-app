import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../../features/auth/data/datasources/auth_remote.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/estimation/data/datasources/estimation_remote.dart';
import '../../features/estimation/presentation/bloc/estimation_bloc.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

final getIt = GetIt.instance;

void setupInjection() {
  getIt.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());
  getIt.registerSingleton<StorageService>(
    StorageService(getIt<FlutterSecureStorage>()),
  );
  getIt.registerSingleton<ApiService>(
    ApiService(getIt<FlutterSecureStorage>()),
  );
  getIt.registerSingleton<SettingsRepository>(SettingsRepositoryImpl());
  getIt.registerSingleton<SettingsCubit>(
    SettingsCubit(getIt<SettingsRepository>()),
  );
  getIt.registerFactory<EstimationRemoteDatasource>(
    () => EstimationRemoteDatasource(getIt<ApiService>()),
  );
  getIt.registerFactory<EstimationBloc>(
    () => EstimationBloc(datasource: getIt<EstimationRemoteDatasource>()),
  );
  getIt.registerFactory<AuthRemoteDatasource>(
    () => AuthRemoteDatasource(getIt<ApiService>()),
  );
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      datasource: getIt<AuthRemoteDatasource>(),
      storage: getIt<StorageService>(),
    ),
  );
}
