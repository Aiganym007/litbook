import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:litbook/features/account/models/user.dart';
import 'package:litbook/features/account/repositories/auth_repository.dart';
import 'package:litbook/features/account/screens/sign_up_screen.dart';
import 'package:litbook/features/account/state/auth_notifier.dart';

class _TestAuthRepository implements AuthRepository {
  int registrationCalls = 0;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    registrationCalls++;

    return User(id: 'test-user', name: name, email: email);
  }

  @override
  Future<User> login({required String email, required String password}) async {
    return User(id: 'test-user', name: 'Test Reader', email: email);
  }

  @override
  Future<User?> restoreSession() async => null;

  @override
  Future<void> logout() async {}
}

void main() {
  late _TestAuthRepository repository;
  late AuthNotifier notifier;

  Future<void> mountScreen(
    WidgetTester tester, {
    VoidCallback? onSignIn,
    double textScale = 1,
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    repository = _TestAuthRepository();
    notifier = AuthNotifier(repository);

    addTearDown(notifier.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifier,
        child: MaterialApp(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: SignUpScreen(onSignIn: onSignIn ?? () {}),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> enterDetails(
    WidgetTester tester, {
    String email = 'alice@example.com',
    String password = 'Reader123!',
    String confirmation = 'Reader123!',
  }) async {
    final fields = find.byType(TextFormField);

    final values = ['Alice Reader', email, password, confirmation];

    for (var i = 0; i < values.length; i++) {
      await tester.ensureVisible(fields.at(i));
      await tester.enterText(fields.at(i), values[i]);
    }

    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.text('Create Account');

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('Registration displays all four fields', (tester) async {
    await mountScreen(tester);

    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
  });

  testWidgets('Empty registration form is rejected', (tester) async {
    await mountScreen(tester);

    await submit(tester);

    expect(repository.registrationCalls, 0);
    expect(find.text('Enter at least 2 characters.'), findsOneWidget);
  });

  testWidgets('Invalid email is rejected', (tester) async {
    await mountScreen(tester);

    await enterDetails(tester, email: 'invalid-email');

    await submit(tester);

    expect(repository.registrationCalls, 0);
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
  });

  testWidgets('Short password is rejected', (tester) async {
    await mountScreen(tester);

    await enterDetails(tester, password: '123', confirmation: '123');

    await submit(tester);

    expect(repository.registrationCalls, 0);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
  });

  testWidgets('Passwords must match', (tester) async {
    await mountScreen(tester);

    await enterDetails(tester, confirmation: 'Different123!');

    await submit(tester);

    expect(repository.registrationCalls, 0);
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('Valid registration authenticates the user', (tester) async {
    await mountScreen(tester);

    await enterDetails(tester);
    await submit(tester);

    expect(repository.registrationCalls, 1);
    expect(notifier.isAuthenticated, isTrue);
    expect(notifier.user?.name, 'Alice Reader');
    expect(notifier.user?.email, 'alice@example.com');
  });

  testWidgets('Sign In button invokes navigation callback', (tester) async {
    var opened = false;

    await mountScreen(tester, onSignIn: () => opened = true);

    final button = find.text('Sign In');

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(opened, isTrue);
  });

  testWidgets('Sign Up supports large text', (tester) async {
    await mountScreen(tester, textScale: 3);

    await tester.ensureVisible(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
