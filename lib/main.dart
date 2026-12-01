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

import 'features/library/repositories/library_repository.dart';
import 'features/library/repositories/fake_library_repository.dart';
import 'features/library/repositories/http_library_repository.dart';
import 'features/library/state/library_notifier.dart';

import 'features/settings/state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsNotifier = SettingsNotifier();
  await settingsNotifier.loadSettings();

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
  final authNotifier = AuthNotifier(authRepository);

  runApp(
    LitBookApp(
      repository: repository,
      settingsNotifier: settingsNotifier,
      authRepository: authRepository,
      authNotifier: authNotifier,
      libraryRepositoryFactory: () {
        if (Env.useFakes) {
          return FakeLibraryRepository();
        }

        return HttpLibraryRepository(
          ApiClient.network(
            host: Env.host,
            secureStore: secureStore,
            authenticated: true,
            onUnauthorized: authNotifier.expireSession,
          ),
        );
      },
    ),
  );
}

class LitBookApp extends StatelessWidget {
  final CatalogueRepository repository;
  final SettingsNotifier? settingsNotifier;
  final AuthRepository? authRepository;
  final AuthNotifier? authNotifier;
  final LibraryRepository Function()? libraryRepositoryFactory;

  const LitBookApp({
    super.key,
    required this.repository,
    this.settingsNotifier,
    this.authRepository,
    this.authNotifier,
    this.libraryRepositoryFactory,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<CatalogueNotifier>(
          create: (_) {
            final notifier = CatalogueNotifier(repository);

            unawaited(
              notifier.load(
                searchBy: settingsNotifier?.defaultSearchFilter ?? 'all',
              ),
            );

            return notifier;
          },
        ),
        ChangeNotifierProvider<AuthNotifier>(
          create: (_) {
            final notifier =
                authNotifier ??
                AuthNotifier(
                  authRepository ?? FakeAuthRepository(SecureStore()),
                );

            unawaited(notifier.restoreSession());

            return notifier;
          },
        ),
        ChangeNotifierProvider<SettingsNotifier>(
          create: (_) {
            final notifier = settingsNotifier ?? SettingsNotifier();

            if (settingsNotifier == null) {
              unawaited(notifier.loadSettings());
            }

            return notifier;
          },
        ),
      ],
      child: _SessionApplication(
        libraryRepositoryFactory:
            libraryRepositoryFactory ?? () => FakeLibraryRepository(),
      ),
    );
  }
}

class _SessionApplication extends StatelessWidget {
  final LibraryRepository Function() libraryRepositoryFactory;

  const _SessionApplication({required this.libraryRepositoryFactory});

  @override
  Widget build(BuildContext context) {
    final userId = context.select<AuthNotifier, String?>(
      (auth) => auth.user?.id,
    );

    if (userId == null) {
      return const _LitBookMaterialApp(key: ValueKey('signed-out'));
    }

    return ChangeNotifierProvider<LibraryNotifier>(
      key: ValueKey('session-$userId'),
      create: (_) {
        final notifier = LibraryNotifier(libraryRepositoryFactory());

        unawaited(notifier.load());

        return notifier;
      },
      child: const _LitBookMaterialApp(),
    );
  }
}

class _LitBookMaterialApp extends StatelessWidget {
  const _LitBookMaterialApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<SettingsNotifier, ThemeMode>(
      (settings) => settings.themeMode,
    );

    return MaterialApp(
      title: 'LitBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const AuthGate(),
    );
  }
}
