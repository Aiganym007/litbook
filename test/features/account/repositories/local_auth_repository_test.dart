import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/core/storage/secure_store.dart';
import 'package:litbook/features/account/repositories/fake_account_profile_repository.dart';
import 'package:litbook/features/account/repositories/local_auth_repository.dart';
import 'package:litbook/features/account/services/password_hasher.dart';

class _MemorySecureStore extends SecureStore {
  final Map<String, String> values = {};

  @override
  Future<void> writeValue(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<String?> readValue(String key) async {
    return values[key];
  }

  @override
  Future<void> deleteValue(String key) async {
    values.remove(key);
  }

  @override
  Future<void> saveToken(String token) async {
    values['token'] = token;
  }

  @override
  Future<String?> readToken() async {
    return values['token'];
  }

  @override
  Future<void> deleteToken() async {
    values.remove('token');
  }
}

class _TestPasswordHasher extends PasswordHasher {
  int _counter = 0;

  @override
  String generateSalt() => 'test-salt-${_counter++}';

  @override
  Future<String> hash(String password, String salt) async {
    return '$salt:$password'.codeUnits.reversed.join('-');
  }

  @override
  Future<bool> verify({
    required String password,
    required String salt,
    required String expectedHash,
  }) async {
    return await hash(password, salt) == expectedHash;
  }
}

void main() {
  late _MemorySecureStore storage;
  late FakeAccountProfileRepository profiles;
  late LocalAuthRepository repository;

  const name = 'Alice Reader';
  const email = 'alice@example.com';
  const password = 'Reader123!';

  LocalAuthRepository createRepository({String namespace = 'real'}) {
    return LocalAuthRepository(
      storage,
      profiles,
      hasher: _TestPasswordHasher(),
      namespace: namespace,
    );
  }

  setUp(() {
    storage = _MemorySecureStore();
    profiles = FakeAccountProfileRepository();
    repository = createRepository();
  });

  test('Registration creates a user and starts a session', () async {
    final user = await repository.register(
      name: name,
      email: email,
      password: password,
    );

    expect(user.name, name);
    expect(user.email, email);
    expect(user.id, isNotEmpty);
    expect(await storage.readToken(), isNotEmpty);
  });

  test('Registration normalizes email and name', () async {
    final user = await repository.register(
      name: '  Alice Reader  ',
      email: ' ALICE@EXAMPLE.COM ',
      password: password,
    );

    expect(user.name, name);
    expect(user.email, email);
  });

  test('Duplicate email is rejected', () async {
    await repository.register(name: name, email: email, password: password);

    await expectLater(
      repository.register(
        name: 'Another Reader',
        email: 'ALICE@EXAMPLE.COM',
        password: password,
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('Invalid email is rejected', () async {
    await expectLater(
      repository.register(
        name: name,
        email: 'invalid-email',
        password: password,
      ),
      throwsA(isA<FormatException>()),
    );

    expect(await storage.readToken(), isNull);
  });

  test('Short password is rejected', () async {
    await expectLater(
      repository.register(name: name, email: email, password: '123'),
      throwsA(isA<FormatException>()),
    );
  });

  test('Demo account email cannot be registered', () async {
    await expectLater(
      repository.register(
        name: name,
        email: 'reader@litbook.com',
        password: password,
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('Registered user can log in again after logout', () async {
    final registered = await repository.register(
      name: name,
      email: email,
      password: password,
    );

    await repository.logout();

    final loggedIn = await repository.login(email: email, password: password);

    expect(loggedIn.id, registered.id);
    expect(loggedIn.email, registered.email);
  });

  test('Incorrect password is rejected', () async {
    await repository.register(name: name, email: email, password: password);

    await repository.logout();

    await expectLater(
      repository.login(email: email, password: 'WrongPassword'),
      throwsA(isA<UnauthorizedException>()),
    );

    expect(await storage.readToken(), isNull);
  });

  test('Unknown account cannot log in', () async {
    await expectLater(
      repository.login(email: 'unknown@example.com', password: password),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('Logout removes the session token', () async {
    await repository.register(name: name, email: email, password: password);

    await repository.logout();

    expect(await storage.readToken(), isNull);
    expect(await repository.restoreSession(), isNull);
  });

  test('Session survives repository recreation', () async {
    final registered = await repository.register(
      name: name,
      email: email,
      password: password,
    );

    final restored = await createRepository().restoreSession();

    expect(restored?.id, registered.id);
    expect(restored?.email, email);
  });

  test('Demo account remains available', () async {
    final user = await repository.login(
      email: 'reader@litbook.com',
      password: 'LitBook123',
    );

    expect(user.id, 'demo-reader');
  });

  test('Fake and real accounts are stored separately', () async {
    await repository.register(name: name, email: email, password: password);

    await repository.logout();

    final fakeRepository = createRepository(namespace: 'fake');

    await expectLater(
      fakeRepository.login(email: email, password: password),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('Failed profile creation does not start a session', () async {
    profiles.failure = const NoConnectionException();

    await expectLater(
      repository.register(name: name, email: email, password: password),
      throwsA(isA<NoConnectionException>()),
    );

    expect(await storage.readToken(), isNull);
    expect(await repository.restoreSession(), isNull);
  });

  test('Different accounts receive different user IDs', () async {
    final first = await repository.register(
      name: name,
      email: email,
      password: password,
    );

    await repository.logout();

    final second = await repository.register(
      name: 'Emma Reader',
      email: 'emma@example.com',
      password: password,
    );

    expect(first.id, isNot(second.id));
  });
}
