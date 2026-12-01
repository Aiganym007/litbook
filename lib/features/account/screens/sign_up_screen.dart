import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_notifier.dart';

class SignUpScreen extends StatefulWidget {
  final VoidCallback onSignIn;

  const SignUpScreen({super.key, required this.onSignIn});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';

    if (name.length < 2) {
      return 'Enter at least 2 characters.';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Please enter your email.';
    }

    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!pattern.hasMatch(email)) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.length < 8) {
      return 'Use at least 8 characters.';
    }

    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password.';
    }

    if (value != _passwordController.text) {
      return 'Passwords do not match.';
    }

    return null;
  }

  Future<void> _submit() async {
    final auth = context.read<AuthNotifier>();

    if (auth.isLoading) return;

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();

    await auth.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  Widget _header(ThemeData theme) {
    return Column(
      children: [
        Icon(
          Icons.auto_stories_outlined,
          size: 64,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Join LitBook',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text('Start your reading journey.', textAlign: TextAlign.center),
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    required bool enabled,
    TextInputType? keyboardType,
    bool password = false,
    bool last = false,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      obscureText: password && _obscurePassword,
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      onChanged: (_) {
        context.read<AuthNotifier>().clearError();

        if (controller == _passwordController &&
            _confirmController.text.isNotEmpty) {
          _formKey.currentState?.validate();
        }
      },
      onFieldSubmitted: last ? (_) => _submit() : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: password
            ? IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: enabled
                    ? () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      }
                    : null,
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    );
  }

  Widget _fields(AuthNotifier auth) {
    return Column(
      children: [
        _field(
          controller: _nameController,
          label: 'Full Name',
          icon: Icons.person_outline,
          validator: _validateName,
          enabled: !auth.isLoading,
          keyboardType: TextInputType.name,
        ),
        const SizedBox(height: 16),
        _field(
          controller: _emailController,
          label: 'Email',
          icon: Icons.email_outlined,
          validator: _validateEmail,
          enabled: !auth.isLoading,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        _field(
          controller: _passwordController,
          label: 'Password',
          icon: Icons.lock_outline,
          validator: _validatePassword,
          enabled: !auth.isLoading,
          password: true,
        ),
        const SizedBox(height: 16),
        _field(
          controller: _confirmController,
          label: 'Confirm Password',
          icon: Icons.lock_outline,
          validator: _validateConfirmation,
          enabled: !auth.isLoading,
          password: true,
          last: true,
        ),
      ],
    );
  }

  Widget _error(AuthNotifier auth, ThemeData theme) {
    final message = auth.errorMessage;

    if (message == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message,
          style: TextStyle(color: theme.colorScheme.onErrorContainer),
        ),
      ),
    );
  }

  Widget _actions(AuthNotifier auth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
          onPressed: auth.isLoading ? null : _submit,
          child: auth.isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Create Account'),
        ),
        const SizedBox(height: 16),
        const Text('Already have an account?', textAlign: TextAlign.center),
        TextButton(
          onPressed: auth.isLoading ? null : widget.onSignIn,
          child: const Text('Sign In'),
        ),
        const SizedBox(height: 16),
        const Text(
          'Educational demo. Use fictional profile details '
          'and a password you do not use elsewhere.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(theme),
                    const SizedBox(height: 32),
                    _fields(auth),
                    _error(auth, theme),
                    const SizedBox(height: 24),
                    _actions(auth),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }
}
