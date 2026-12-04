import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  final FlutterSecureStorage _storage;

  StorageService(this._storage);

  Future<void> saveToken(String token) =>
      _storage.write(key: 'access_token', value: token);

  Future<String?> getToken() => _storage.read(key: 'access_token');

  Future<void> saveUserId(String id) =>
      _storage.write(key: 'user_id', value: id);

  Future<String?> getUserId() => _storage.read(key: 'user_id');

  Future<void> saveUserName(String name) =>
      _storage.write(key: 'user_name', value: name);

  Future<String?> getUserName() => _storage.read(key: 'user_name');

  Future<void> clear() => _storage.deleteAll();
}
