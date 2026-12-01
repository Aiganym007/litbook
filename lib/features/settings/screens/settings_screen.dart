import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../account/screens/profile_screen.dart';
import '../../account/state/auth_notifier.dart';
import '../state/settings_notifier.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _selectTheme(BuildContext context) async {
    final settings = context.read<SettingsNotifier>();

    final selected = await showDialog<ThemeMode>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Choose Theme'),
          children: [
            _themeOption(
              dialogContext,
              mode: ThemeMode.light,
              current: settings.themeMode,
              icon: Icons.light_mode_outlined,
              label: 'Light',
            ),
            _themeOption(
              dialogContext,
              mode: ThemeMode.dark,
              current: settings.themeMode,
              icon: Icons.dark_mode_outlined,
              label: 'Dark',
            ),
            _themeOption(
              dialogContext,
              mode: ThemeMode.system,
              current: settings.themeMode,
              icon: Icons.settings_brightness,
              label: 'System',
            ),
          ],
        );
      },
    );

    if (selected == null || !context.mounted) {
      return;
    }

    final saved = await settings.setThemeMode(selected);

    if (!context.mounted) return;

    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(settings.errorMessage ?? 'Unable to update theme.'),
        ),
      );
    }
  }

  Widget _themeOption(
    BuildContext context, {
    required ThemeMode mode,
    required ThemeMode current,
    required IconData icon,
    required String label,
  }) {
    return SimpleDialogOption(
      onPressed: () {
        Navigator.pop(context, mode);
      },
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 16),
          Expanded(child: Text(label)),
          if (mode == current) const Icon(Icons.check_circle_outline),
        ],
      ),
    );
  }

  Future<void> _selectDefaultFilter(BuildContext context) async {
    final settings = context.read<SettingsNotifier>();

    if (settings.isLoading) return;

    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text('Default Search Filter'),
          children: [
            for (final filter in SettingsNotifier.searchFilters)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogContext, filter),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        filter[0].toUpperCase() + filter.substring(1),
                      ),
                    ),
                    if (settings.defaultSearchFilter == filter)
                      const Icon(Icons.check_circle_outline),
                  ],
                ),
              ),
          ],
        );
      },
    );

    if (selected == null || !context.mounted) return;

    final saved = await settings.setDefaultSearchFilter(selected);

    if (!context.mounted) return;

    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            settings.errorMessage ?? 'Unable to save search filter.',
          ),
        ),
      );
    }
  }

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthNotifier>();

    if (auth.isLoading) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign out?'),
          content: const Text(
            'Are you sure you want to sign out '
            'of your LitBook account?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    await auth.logout();

    if (!context.mounted) return;

    if (!auth.isAuthenticated) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Unable to sign out.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();

    final auth = context.watch<AuthNotifier>();

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('Account', style: theme.textTheme.titleMedium),
            ),
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(auth.user?.name ?? 'User'),
                subtitle: Text(auth.user?.email ?? 'Not signed in'),
                trailing: const Icon(Icons.chevron_right),
                onTap: auth.isAuthenticated
                    ? () {
                        unawaited(
                          Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => const ProfileScreen(),
                            ),
                          ),
                        );
                      }
                    : null,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('Appearance', style: theme.textTheme.titleMedium),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text('Theme'),
                subtitle: Text(settings.themeLabel),
                trailing: settings.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: settings.isLoading
                    ? null
                    : () {
                        unawaited(_selectTheme(context));
                      },
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                'Catalogue Preferences',
                style: theme.textTheme.titleMedium,
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.filter_list),
                title: const Text('Default Search Filter'),
                subtitle: Text(settings.filterLabel),
                trailing: const Icon(Icons.chevron_right),
                onTap: settings.isLoading
                    ? null
                    : () => unawaited(_selectDefaultFilter(context)),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('Information', style: theme.textTheme.titleMedium),
            ),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About LitBook'),
                    subtitle: const Text('Application information and version'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      unawaited(
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const AboutScreen(),
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Open Source Licenses'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      showLicensePage(
                        context: context,
                        applicationName: 'LitBook',
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (settings.errorMessage != null)
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.error_outline,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(settings.errorMessage ?? ''),
                  trailing: IconButton(
                    tooltip: 'Dismiss',
                    onPressed: settings.clearError,
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
            if (auth.isAuthenticated)
              Card(
                child: ListTile(
                  leading: Icon(Icons.logout, color: theme.colorScheme.error),
                  title: Text(
                    'Sign Out',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  subtitle: const Text('End your current session'),
                  trailing: auth.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: auth.isLoading
                      ? null
                      : () {
                          unawaited(_logout(context));
                        },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
