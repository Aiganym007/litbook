import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'core/theme/app_theme.dart';
import 'features/catalogue/repositories/catalogue_repository.dart';
import 'features/catalogue/repositories/fake_catalogue_repository.dart';
import 'features/catalogue/repositories/http_catalogue_repository.dart';
import 'features/catalogue/screens/catalogue_screen.dart';
import 'features/catalogue/state/catalogue_notifier.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final CatalogueRepository repository = Env.useFakes
      ? FakeCatalogueRepository()
      : HttpCatalogueRepository(
          ApiClient(
            http.Client(),
            host: Env.catalogueHost,
            secureStore: SecureStore(),
            authenticated: false,
          ),
        );

  runApp(LitBookApp(repository: repository));
}

class LitBookApp extends StatelessWidget {
  final CatalogueRepository repository;

  const LitBookApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final notifier = CatalogueNotifier(repository);
        unawaited(notifier.load());
        return notifier;
      },
      child: MaterialApp(
        title: 'LitBook',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.light,
        home: const CatalogueScreen(),
      ),
    );
  }
}
