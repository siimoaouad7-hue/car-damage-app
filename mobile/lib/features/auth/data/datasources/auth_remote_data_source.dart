import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/auth_session_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> login(String email, String password);
  Future<AuthSessionModel> register(String email, String password, String fullName);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._api);
  final ApiClient _api;

  @override
  Future<AuthSessionModel> login(String email, String password) async {
    final data = await _api.post(
      ApiConstants.authLogin,
      data: {'email': email, 'password': password},
    );
    return AuthSessionModel.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<AuthSessionModel> register(String email, String password, String fullName) async {
    final data = await _api.post(
      ApiConstants.authRegister,
      data: {'email': email, 'password': password, 'full_name': fullName},
    );
    return AuthSessionModel.fromJson(data as Map<String, dynamic>);
  }
}
