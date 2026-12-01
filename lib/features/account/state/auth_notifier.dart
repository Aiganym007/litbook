import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthNotifier extends ChangeNotifier {
  final AuthRepository _repository;

  AuthNotifier(this._repository);

  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _errorMessage;
  bool _disposed = false;

  AuthStatus get status => _status;

  User? get user => _user;

  String? get errorMessage => _errorMessage;

  bool get isLoading => _status == AuthStatus.loading;

  bool get isAuthenticated => _user != null;

  Future<void> restoreSession() async {
    if (isLoading || _disposed) return;

    _status = AuthStatus.loading;
    _errorMessage = null;
    _notify();

    try {
      _user = await _repository.restoreSession();

      _status = _user == null
          ? AuthStatus.unauthenticated
          : AuthStatus.authenticated;
    } catch (_) {
      _user = null;
      _status = AuthStatus.error;
      _errorMessage = 'Unable to restore the session.';
    } finally {
      _notify();
    }
  }

  Future<void> login({required String email, required String password}) async {
    if (isLoading || isAuthenticated || _disposed) return;

    _status = AuthStatus.loading;
    _errorMessage = null;
    _notify();

    try {
      _user = await _repository.login(email: email, password: password);

      _status = AuthStatus.authenticated;
    } on UnauthorizedException {
      _user = null;
      _status = AuthStatus.error;
      _errorMessage = 'Invalid email or password.';
    } on ApiException catch (error) {
      _user = null;
      _status = AuthStatus.error;
      _errorMessage = error.message;
    } catch (_) {
      _user = null;
      _status = AuthStatus.error;
      _errorMessage = 'Unable to sign in. Please try again.';
    } finally {
      _notify();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (isLoading || isAuthenticated || _disposed) {
      return false;
    }

    _status = AuthStatus.loading;
    _errorMessage = null;
    _notify();

    try {
      final user = await _repository.register(
        name: name,
        email: email,
        password: password,
      );

      if (_disposed) return false;

      _user = user;
      _status = AuthStatus.authenticated;

      return true;
    } on FormatException catch (error) {
      _user = null;
      _status = AuthStatus.error;
      _errorMessage = error.message;

      return false;
    } on ApiException catch (error) {
      _user = null;
      _status = AuthStatus.error;

      _errorMessage = switch (error) {
        NoConnectionException() => 'No internet connection. Please try again.',
        UnauthorizedException() => 'Registration was not authorized.',
        NotFoundException() => 'Registration service is unavailable.',
        ClientException(:final statusCode) =>
          'Registration failed ($statusCode).',
        ServerException(:final statusCode) =>
          'Server error ($statusCode). Please try again.',
        BadResponseException() =>
          'The registration service returned invalid data.',
      };

      return false;
    } catch (_) {
      _user = null;
      _status = AuthStatus.error;
      _errorMessage = 'Unable to create your account. Please try again.';

      return false;
    } finally {
      _notify();
    }
  }

  Future<void> logout() async {
    if (isLoading || _disposed) return;

    _status = AuthStatus.loading;
    _errorMessage = null;
    _notify();

    try {
      await _repository.logout();

      _user = null;
      _status = AuthStatus.unauthenticated;
    } catch (_) {
      _status = AuthStatus.error;
      _errorMessage = 'Unable to sign out. Please try again.';
    } finally {
      _notify();
    }
  }

  bool _expiringSession = false;

  Future<void> expireSession() async {
    if (_disposed || _expiringSession || _user == null) return;

    _expiringSession = true;
    _status = AuthStatus.loading;
    _notify();

    try {
      await _repository.logout();
    } catch (_) {
      debugPrint('Unable to delete expired session token.');
    } finally {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _errorMessage = 'Your session has expired. Please sign in again.';
      _expiringSession = false;
      _notify();
    }
  }

  void clearError() {
    if (_disposed || _status != AuthStatus.error) return;

    _errorMessage = null;
    _status = _user == null
        ? AuthStatus.unauthenticated
        : AuthStatus.authenticated;

    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
