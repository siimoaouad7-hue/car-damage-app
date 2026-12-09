import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_profile_model.dart';

/// Compte MaScan côté serveur (le jeton Firebase est ajouté par le client réseau).
abstract interface class AuthRemoteDataSource {
  /// NotFoundFailure si le compte MaScan n'est pas encore créé.
  Future<UserProfileModel> me();

  Future<UserProfileModel> createProfile(String fullName, {String accountType = 'client'});

  /// Efface le compte MaScan et ses données (NotFoundFailure s'il n'existe plus).
  Future<void> deleteMe();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._api);
  final ApiClient _api;

  @override
  Future<UserProfileModel> me() async =>
      UserProfileModel.fromJson(await _api.get(ApiConstants.authMe) as Map<String, dynamic>);

  @override
  Future<UserProfileModel> createProfile(String fullName, {String accountType = 'client'}) async =>
      UserProfileModel.fromJson(await _api.post(ApiConstants.authProfile, data: {
        'full_name': fullName,
        'account_type': accountType,
      }) as Map<String, dynamic>);

  @override
  Future<void> deleteMe() => _api.delete(ApiConstants.authMe);
}
