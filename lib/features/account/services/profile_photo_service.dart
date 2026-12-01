import 'package:flutter/foundation.dart';

import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ProfilePhotoStatus {
  success,
  cancelled,
  denied,
  permanentlyDenied,
  failed,
}

class ProfilePhotoResult {
  final ProfilePhotoStatus status;
  final String? path;
  final String? message;

  const ProfilePhotoResult({required this.status, this.path, this.message});
}

class ProfilePhotoService {
  final ImagePicker _picker;

  ProfilePhotoService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  String _userKey(String userId) {
    return base64Url.encode(utf8.encode(userId));
  }

  String _storageKey(String userId) {
    return 'profile_photo_${_userKey(userId)}';
  }

  Future<String?> loadPhoto(String userId) async {
    final preferences = await SharedPreferences.getInstance();

    final key = _storageKey(userId);
    final path = preferences.getString(key);

    if (path == null) return null;

    if (!await File(path).exists()) {
      await preferences.remove(key);
      return null;
    }

    return path;
  }

  Future<ProfilePhotoResult> pickPhoto({
    required String userId,
    required ImageSource source,
  }) async {
    try {
      if (source == ImageSource.camera) {
        final permission = await Permission.camera.request();

        if (permission.isPermanentlyDenied || permission.isRestricted) {
          return const ProfilePhotoResult(
            status: ProfilePhotoStatus.permanentlyDenied,
            message:
                'Camera access is restricted. '
                'Check your device settings.',
          );
        }

        if (!permission.isGranted) {
          return const ProfilePhotoResult(
            status: ProfilePhotoStatus.denied,
            message: 'Camera permission was denied.',
          );
        }
      }

      final selected = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (selected == null) {
        return const ProfilePhotoResult(status: ProfilePhotoStatus.cancelled);
      }

      return await _savePhoto(userId, selected);
    } catch (_) {
      return const ProfilePhotoResult(
        status: ProfilePhotoStatus.failed,
        message:
            'Unable to select or save the photo. '
            'Please try again.',
      );
    }
  }

  Future<ProfilePhotoResult> _savePhoto(String userId, XFile selected) async {
    final directory = await getApplicationDocumentsDirectory();

    final photoDirectory = Directory('${directory.path}/profile_photos');

    await photoDirectory.create(recursive: true);

    final preferences = await SharedPreferences.getInstance();

    final key = _storageKey(userId);
    final previousPath = preferences.getString(key);

    final extension = selected.name.split('.').last.toLowerCase();

    const allowedExtensions = {'jpg', 'jpeg', 'png', 'webp', 'heic', 'heif'};

    final safeExtension = allowedExtensions.contains(extension)
        ? extension
        : 'jpg';

    final timestamp = DateTime.now().microsecondsSinceEpoch;

    final newPath =
        '${photoDirectory.path}/'
        '${_userKey(userId)}_$timestamp.$safeExtension';

    final savedFile = await File(selected.path).copy(newPath);

    final saved = await preferences.setString(key, savedFile.path);

    if (!saved) {
      await savedFile.delete();

      return const ProfilePhotoResult(
        status: ProfilePhotoStatus.failed,
        message: 'Unable to save the photo.',
      );
    }

    if (previousPath != null && previousPath != savedFile.path) {
      try {
        final previousFile = File(previousPath);

        if (await previousFile.exists()) {
          await previousFile.delete();
        }
      } catch (error) {
        if (kDebugMode) {
          debugPrint(
            'Unable to remove previous profile photo: '
            '${error.runtimeType}',
          );
        }
      }
    }

    return ProfilePhotoResult(
      status: ProfilePhotoStatus.success,
      path: savedFile.path,
    );
  }

  Future<void> removePhoto(String userId) async {
    final preferences = await SharedPreferences.getInstance();

    final key = _storageKey(userId);
    final path = preferences.getString(key);

    if (path != null) {
      final file = File(path);

      if (await file.exists()) {
        await file.delete();
      }
    }

    final removed = await preferences.remove(key);

    if (!removed) {
      throw StateError('Unable to remove profile photo.');
    }
  }

  Future<bool> openDeviceSettings() {
    return openAppSettings();
  }
}
