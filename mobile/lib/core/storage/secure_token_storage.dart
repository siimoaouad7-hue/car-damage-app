import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'token_storage.dart';

/// Implémentation chiffrée de [TokenStorage] (Keychain / Keystore).
class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _kToken = 'access_token';
  static const _kUserId = 'user_id';
  static const _kUserName = 'user_name';

  @override
  Future<void> saveSession({
    required String token,
    required String userId,
    required String fullName,
  }) async {
    await _storage.write(key: _kToken, value: token);
    await _storage.write(key: _kUserId, value: userId);
    await _storage.write(key: _kUserName, value: fullName);
  }

  @override
  Future<String?> readToken() => _storage.read(key: _kToken);

  @override
  Future<({String id, String fullName})?> readUser() async {
    if (await readToken() == null) return null;
    return (
      id: await _storage.read(key: _kUserId) ?? '',
      fullName: await _storage.read(key: _kUserName) ?? '',
    );
  }

  @override
  Future<void> clear() => _storage.deleteAll();
}
