import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:litbook/core/theme/app_theme.dart';
import 'package:litbook/features/catalogue/repositories/catalogue_repository.dart';
import 'package:litbook/features/catalogue/screens/catalogue_screen.dart';
import 'package:litbook/features/catalogue/state/catalogue_notifier.dart';

class CatalogueTestApp extends StatelessWidget {
  final CatalogueRepository repository;

  const CatalogueTestApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final notifier = CatalogueNotifier(repository);
        unawaited(notifier.load());
        return notifier;
      },
      child: MaterialApp(theme: AppTheme.light, home: const CatalogueScreen()),
    );
  }
}
