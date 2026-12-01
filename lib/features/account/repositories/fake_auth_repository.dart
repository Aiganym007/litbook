import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import '../models/user.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  final SecureStore _secureStore;

  static const String demoEmail = 'reader@litbook.com';
  static const String demoPassword = 'LitBook123';

  static const String _demoToken = 'litbook-demo-session';

  static const User _demoUser = User(
    id: '1',
    name: 'LitBook Reader',
    email: demoEmail,
  );

  FakeAuthRepository(this._secureStore);

  @override
  Future<User> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail != demoEmail || password != demoPassword) {
      throw const UnauthorizedException();
    }

    await _secureStore.saveToken(_demoToken);

    return _demoUser;
  }

  @override
  Future<User?> restoreSession() async {
    final token = await _secureStore.readToken();

    if (token == _demoToken) {
      return _demoUser;
    }

    if (token != null) {
      await _secureStore.deleteToken();
    }

    return null;
  }

  @override
  Future<void> logout() async {
    await _secureStore.deleteToken();
  }
}
