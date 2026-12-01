import 'dart:convert';

import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import '../models/demo_credentials.dart';
import '../models/user.dart';
import '../services/password_hasher.dart';
import 'account_profile_repository.dart';
import 'auth_repository.dart';

class LocalAuthRepository implements AuthRepository {
  final SecureStore _storage;
  final AccountProfileRepository _profiles;
  final PasswordHasher _hasher;
  final String _namespace;

  static const User _demoUser = User(
    id: 'demo-reader',
    name: 'LitBook Reader',
    email: DemoCredentials.email,
  );

  LocalAuthRepository(
    this._storage,
    this._profiles, {
    PasswordHasher? hasher,
    this._namespace = 'real',
  }) : _hasher = hasher ?? PasswordHasher();

  String get _sessionKey => 'litbook_session_$_namespace';

  String _normalizeEmail(String email) {
    return email.trim().toLowerCase();
  }

  String _accountKey(String email) {
    final encoded = base64Url.encode(utf8.encode(email));

    return 'litbook_account_${_namespace}_$encoded';
  }

  Map<String, dynamic> _decode(String value) {
    return jsonDecode(value) as Map<String, dynamic>;
  }

  Future<void> _startSession(User user) async {
    final token =
        '${_namespace}_${_hasher.generateSalt()}'
        '_${_hasher.generateSalt()}';

    await _storage.writeValue(
      _sessionKey,
      jsonEncode({'token': token, 'user': user.toJson()}),
    );

    await _storage.saveToken(token);
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final normalizedName = name.trim();

    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (normalizedName.isEmpty ||
        !emailPattern.hasMatch(normalizedEmail) ||
        password.length < 8) {
      throw const FormatException('Invalid registration details.');
    }

    if (normalizedEmail == DemoCredentials.email) {
      throw const FormatException(
        'This email is already reserved for the demo account.',
      );
    }

    final key = _accountKey(normalizedEmail);
    final existing = await _storage.readValue(key);

    if (existing != null) {
      throw const FormatException(
        'An account with this email already exists on this device.',
      );
    }

    final salt = _hasher.generateSalt();
    final hash = await _hasher.hash(password, salt);

    final user = await _profiles.createProfile(
      name: normalizedName,
      email: normalizedEmail,
    );

    await _storage.writeValue(
      key,
      jsonEncode({'user': user.toJson(), 'salt': salt, 'hash': hash}),
    );

    await _startSession(user);

    return user;
  }

  @override
  Future<User> login({required String email, required String password}) async {
    final normalizedEmail = _normalizeEmail(email);

    if (normalizedEmail == DemoCredentials.email) {
      if (password != DemoCredentials.password) {
        throw const UnauthorizedException();
      }

      await _startSession(_demoUser);

      return _demoUser;
    }

    final stored = await _storage.readValue(_accountKey(normalizedEmail));

    if (stored == null) {
      throw const UnauthorizedException();
    }

    final account = _decode(stored);

    final valid = await _hasher.verify(
      password: password,
      salt: account['salt'] as String,
      expectedHash: account['hash'] as String,
    );

    if (!valid) {
      throw const UnauthorizedException();
    }

    final user = User.fromJson(account['user'] as Map<String, dynamic>);

    await _startSession(user);

    return user;
  }

  @override
  Future<User?> restoreSession() async {
    final token = await _storage.readToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    final stored = await _storage.readValue(_sessionKey);

    if (stored == null) {
      await logout();
      return null;
    }

    try {
      final session = _decode(stored);

      if (session['token'] != token) {
        await logout();
        return null;
      }

      return User.fromJson(session['user'] as Map<String, dynamic>);
    } on FormatException {
      await logout();
      return null;
    } on TypeError {
      await logout();
      return null;
    }
  }

  @override
  Future<void> logout() async {
    await _storage.deleteToken();
    await _storage.deleteValue(_sessionKey);
  }
}
