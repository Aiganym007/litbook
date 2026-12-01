import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'auth_token';

  SecureStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveToken(String token) {
    return _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> readToken() {
    return _storage.read(key: _tokenKey);
  }

  Future<void> deleteToken() {
    return _storage.delete(key: _tokenKey);
  }

  Future<void> writeValue(String key, String value) {
    return _storage.write(key: key, value: value);
  }

  Future<String?> readValue(String key) {
    return _storage.read(key: key);
  }

  Future<void> deleteValue(String key) {
    return _storage.delete(key: key);
  }
}
