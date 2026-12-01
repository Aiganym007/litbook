import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/main_shell.dart';
import '../../../core/widgets/loading_view.dart';

import '../state/auth_notifier.dart';
import 'login_screen.dart';
import 'sign_up_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _showSignUp = false;

  void _openSignUp() {
    context.read<AuthNotifier>().clearError();

    setState(() {
      _showSignUp = true;
    });
  }

  void _openSignIn() {
    context.read<AuthNotifier>().clearError();

    setState(() {
      _showSignUp = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    if (auth.status == AuthStatus.initial) {
      return const Scaffold(body: LoadingView());
    }

    if (auth.isAuthenticated) {
      return const MainShell();
    }

    if (_showSignUp) {
      return SignUpScreen(
        onSignIn: _openSignIn,
      );
    }

    return LoginScreen(
      onSignUp: _openSignUp,
    );
  }
}
