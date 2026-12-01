import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../catalogue/screens/catalogue_screen.dart';
import '../state/auth_notifier.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    if (auth.status == AuthStatus.initial ||
        (auth.isLoading &&
            auth.user == null &&
            auth.status == AuthStatus.loading &&
            auth.errorMessage == null)) {
      if (auth.status == AuthStatus.initial) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
    }

    if (auth.isAuthenticated) {
      return const CatalogueScreen();
    }

    return const LoginScreen();
  }
}
