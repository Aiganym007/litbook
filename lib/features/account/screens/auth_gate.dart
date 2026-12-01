import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/main_shell.dart';
import '../../../core/widgets/loading_view.dart';

import '../state/auth_notifier.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    if (auth.status == AuthStatus.initial) {
      return const Scaffold(body: LoadingView());
    }

    if (auth.isAuthenticated) {
      return const MainShell();
    }

    return const LoginScreen();
  }
}
