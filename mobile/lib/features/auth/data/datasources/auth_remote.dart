import '../../../../core/services/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../shared/models/auth_model.dart';

class AuthRemoteDatasource {
  final ApiService _api;

  AuthRemoteDatasource(this._api);

  Future<AuthToken> login(String email, String password) async {
    final response = await _api.post(
      ApiConstants.authLogin,
      data: {'email': email, 'password': password},
    );
    return AuthToken.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AuthToken> register(String email, String password, String fullName) async {
    final response = await _api.post(
      ApiConstants.authRegister,
      data: {'email': email, 'password': password, 'full_name': fullName},
    );
    return AuthToken.fromJson(response.data as Map<String, dynamic>);
  }
}
