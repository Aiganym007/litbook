import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/user.dart';
import '../services/profile_photo_service.dart';
import '../state/auth_notifier.dart';
import '../state/profile_notifier.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthNotifier>().user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: Text('Please sign in first.')),
      );
    }

    return ChangeNotifierProvider(
      key: ValueKey(user.id),
      create: (_) {
        final notifier = ProfileNotifier(
          userId: user.id,
          service: ProfilePhotoService(),
        );

        unawaited(notifier.loadPhoto());

        return notifier;
      },
      child: _ProfileContent(user: user),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final User user;

  const _ProfileContent({required this.user});

  Future<void> _changePhoto(BuildContext context, ImageSource source) async {
    final notifier = context.read<ProfileNotifier>();

    final status = await notifier.changePhoto(source);

    if (!context.mounted) return;

    switch (status) {
      case ProfilePhotoStatus.success:
        _showMessage(context, 'Profile photo updated.');
        break;

      case ProfilePhotoStatus.cancelled:
        break;

      case ProfilePhotoStatus.denied:
        _showMessage(context, notifier.errorMessage ?? 'Permission denied.');
        break;

      case ProfilePhotoStatus.permanentlyDenied:
        await _showPermissionDialog(context);
        break;

      case ProfilePhotoStatus.failed:
        _showMessage(
          context,
          notifier.errorMessage ?? 'Unable to update the photo.',
        );
        break;
    }
  }

  Future<void> _showPermissionDialog(BuildContext context) async {
    final notifier = context.read<ProfileNotifier>();

    final openSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Permission required'),
          content: const Text(
            'Camera access is unavailable. '
            'Check the application permissions '
            'in your device settings.',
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
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );

    if (openSettings != true || !context.mounted) {
      return;
    }

    final opened = await notifier.openSettings();

    if (!context.mounted) return;

    if (!opened) {
      _showMessage(context, 'Unable to open device settings.');
    }
  }

  Future<void> _removePhoto(BuildContext context) async {
    final notifier = context.read<ProfileNotifier>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove profile photo?'),
          content: const Text(
            'Your current profile photo '
            'will be removed.',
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
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final removed = await notifier.removePhoto();

    if (!context.mounted) return;

    _showMessage(
      context,
      removed
          ? 'Profile photo removed.'
          : notifier.errorMessage ?? 'Unable to remove the photo.',
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showPhotoOptions(BuildContext context) async {
    final notifier = context.read<ProfileNotifier>();

    if (notifier.isLoading) return;

    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('Profile Photo'),
                subtitle: Text('Choose an option'),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(sheetContext, 'camera');
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext, 'gallery');
                },
              ),
              if (notifier.hasPhoto)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: Theme.of(sheetContext).colorScheme.error,
                  ),
                  title: const Text('Remove Photo'),
                  onTap: () {
                    Navigator.pop(sheetContext, 'remove');
                  },
                ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );

    if (!context.mounted) return;

    switch (action) {
      case 'camera':
        await _changePhoto(context, ImageSource.camera);
        break;

      case 'gallery':
        await _changePhoto(context, ImageSource.gallery);
        break;

      case 'remove':
        await _removePhoto(context);
        break;
    }
  }

  Widget _avatar(BuildContext context, ProfileNotifier profile) {
    final path = profile.photoPath;
    final theme = Theme.of(context);

    return Stack(
      alignment: Alignment.center,
      children: [
        CircleAvatar(
          radius: 64,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: path == null
              ? Icon(
                  Icons.person_outline,
                  size: 64,
                  color: theme.colorScheme.primary,
                )
              : ClipOval(
                  child: Image.file(
                    File(path),
                    width: 128,
                    height: 128,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.person_outline, size: 64);
                    },
                  ),
                ),
        ),
        if (profile.isLoading) const CircularProgressIndicator(),
      ],
    );
  }

  List<Widget> _profileHeader(
    BuildContext context,
    ProfileNotifier profile,
    ThemeData theme,
  ) {
    return [
      const SizedBox(height: 20),
      Center(child: _avatar(context, profile)),
      const SizedBox(height: 16),
      Center(
        child: OutlinedButton.icon(
          onPressed: profile.isLoading
              ? null
              : () {
                  unawaited(_showPhotoOptions(context));
                },
          icon: const Icon(Icons.camera_alt_outlined),
          label: const Text('Change Photo'),
        ),
      ),
      const SizedBox(height: 20),
      Text(
        user.name,
        textAlign: TextAlign.center,
        style: theme.textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      Text(
        user.email,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyLarge,
      ),
    ];
  }

  List<Widget> _accountInformation(ThemeData theme) {
    return [
      const SizedBox(height: 32),
      const Divider(),
      const SizedBox(height: 16),
      Text('Account Information', style: theme.textTheme.titleLarge),
      const SizedBox(height: 12),
      Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Full Name'),
              subtitle: Text(user.name),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('Email Address'),
              subtitle: Text(user.email),
            ),
            const Divider(height: 1),
            const ListTile(
              leading: Icon(Icons.verified_user_outlined),
              title: Text('Account Status'),
              subtitle: Text('Signed in'),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _photoActions(
    BuildContext context,
    ProfileNotifier profile,
    ThemeData theme,
    String? errorMessage,
  ) {
    return [
      const SizedBox(height: 16),
      if (errorMessage != null)
        Card(
          child: ListTile(
            leading: Icon(Icons.info_outline, color: theme.colorScheme.error),
            title: Text(errorMessage),
            trailing: IconButton(
              tooltip: 'Dismiss',
              onPressed: profile.clearError,
              icon: const Icon(Icons.close),
            ),
          ),
        ),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: profile.isLoading
            ? null
            : () {
                unawaited(_showPhotoOptions(context));
              },
        icon: const Icon(Icons.photo_library_outlined),
        label: const Text('Manage Profile Photo'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileNotifier>();
    final errorMessage = profile.errorMessage;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ..._profileHeader(context, profile, theme),
            ..._accountInformation(theme),
            ..._photoActions(context, profile, theme, errorMessage),
          ],
        ),
      ),
    );
  }
}
