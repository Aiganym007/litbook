import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'core/theme/app_theme.dart';

import 'features/account/repositories/auth_repository.dart';
import 'features/account/repositories/fake_auth_repository.dart';
import 'features/account/screens/auth_gate.dart';
import 'features/account/state/auth_notifier.dart';

import 'features/catalogue/repositories/catalogue_repository.dart';
import 'features/catalogue/repositories/fake_catalogue_repository.dart';
import 'features/catalogue/repositories/http_catalogue_repository.dart';
import 'features/catalogue/state/catalogue_notifier.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final secureStore = SecureStore();

  final CatalogueRepository repository = Env.useFakes
      ? FakeCatalogueRepository()
      : HttpCatalogueRepository(
          ApiClient.network(
            host: Env.catalogueHost,
            secureStore: secureStore,
            authenticated: false,
          ),
        );

  final AuthRepository authRepository = FakeAuthRepository(secureStore);

  runApp(LitBookApp(repository: repository, authRepository: authRepository));
}

class LitBookApp extends StatelessWidget {
  final CatalogueRepository repository;
  final AuthRepository? authRepository;

  const LitBookApp({super.key, required this.repository, this.authRepository});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final notifier = CatalogueNotifier(repository);
            unawaited(notifier.load());
            return notifier;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = AuthNotifier(
              authRepository ?? FakeAuthRepository(SecureStore()),
            );

            unawaited(notifier.restoreSession());

            return notifier;
          },
        ),
      ],
      child: MaterialApp(
        title: 'LitBook',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.light,
        home: const AuthGate(),
      ),
    );
  }
}
