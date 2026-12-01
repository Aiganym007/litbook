import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/features/account/models/user.dart';
import 'package:litbook/features/account/repositories/auth_repository.dart';
import 'package:litbook/features/account/state/auth_notifier.dart';

class _TestAuthRepository implements AuthRepository {
  static const testUser = User(
    id: '1',
    name: 'Test Reader',
    email: 'reader@example.com',
  );

  User? session;
  ApiException? failure;
  Completer<User>? pendingLogin;

  int loginCalls = 0;
  int logoutCalls = 0;

  @override
  Future<User> login({required String email, required String password}) async {
    loginCalls++;

    final error = failure;

    if (error != null) {
      throw error;
    }

    final pending = pendingLogin;

    if (pending != null) {
      final user = await pending.future;
      session = user;
      return user;
    }

    session = testUser;
    return testUser;
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final user = User(id: '2', name: name, email: email);

    session = user;
    return user;
  }

  @override
  Future<User?> restoreSession() async {
    return session;
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    session = null;
  }
}

void main() {
  late _TestAuthRepository repository;
  late AuthNotifier notifier;

  setUp(() {
    repository = _TestAuthRepository();
    notifier = AuthNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  Future<void> login() {
    return notifier.login(email: 'reader@example.com', password: 'Reader123!');
  }

  test('Initial authentication state is correct', () {
    expect(notifier.status, AuthStatus.initial);
    expect(notifier.user, isNull);
    expect(notifier.isAuthenticated, isFalse);
  });

  test('Successful login authenticates the user', () async {
    await login();

    expect(notifier.status, AuthStatus.authenticated);
    expect(notifier.isAuthenticated, isTrue);
    expect(notifier.user?.id, '1');
    expect(notifier.errorMessage, isNull);
  });

  test('Wrong password produces authentication error', () async {
    repository.failure = const UnauthorizedException();

    await login();

    expect(notifier.status, AuthStatus.error);
    expect(notifier.isAuthenticated, isFalse);
    expect(notifier.user, isNull);
    expect(notifier.errorMessage, isNotEmpty);
  });

  test('Offline login produces an error', () async {
    repository.failure = const NoConnectionException();

    await login();

    expect(notifier.status, AuthStatus.error);
    expect(notifier.isAuthenticated, isFalse);
    expect(notifier.errorMessage, isNotEmpty);
  });

  test('Stored session restores authenticated user', () async {
    repository.session = _TestAuthRepository.testUser;

    await notifier.restoreSession();

    expect(notifier.status, AuthStatus.authenticated);
    expect(notifier.user?.id, '1');
  });

  test('Missing session returns unauthenticated state', () async {
    await notifier.restoreSession();

    expect(notifier.status, AuthStatus.unauthenticated);
    expect(notifier.user, isNull);
  });

  test('Logout clears authenticated state', () async {
    await login();

    await notifier.logout();

    expect(notifier.user, isNull);
    expect(notifier.isAuthenticated, isFalse);
    expect(notifier.status, AuthStatus.unauthenticated);
    expect(repository.logoutCalls, 1);
  });

  test('Expired session signs the user out', () async {
    await login();

    await notifier.expireSession();

    expect(notifier.isAuthenticated, isFalse);
    expect(notifier.user, isNull);
    expect(repository.logoutCalls, 1);
  });

  test('Repeated login is blocked during loading', () async {
    final pending = Completer<User>();

    repository.pendingLogin = pending;

    final first = login();

    expect(notifier.isLoading, isTrue);

    await login();

    expect(repository.loginCalls, 1);

    pending.complete(_TestAuthRepository.testUser);

    await first;

    expect(notifier.isAuthenticated, isTrue);
    expect(notifier.isLoading, isFalse);
  });

  test('Successful registration updates authentication state', () async {
    final registered = await notifier.register(
      name: 'Alice Reader',
      email: 'alice@example.com',
      password: 'Reader123!',
    );

    expect(registered, isTrue);
    expect(notifier.status, AuthStatus.authenticated);
    expect(notifier.user?.name, 'Alice Reader');
    expect(notifier.user?.email, 'alice@example.com');
  });

  test('Clear error restores unauthenticated state', () async {
    repository.failure = const UnauthorizedException();

    await login();

    notifier.clearError();

    expect(notifier.errorMessage, isNull);
    expect(notifier.status, AuthStatus.unauthenticated);
  });
}
