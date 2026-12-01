import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../services/profile_photo_service.dart';

class ProfileNotifier extends ChangeNotifier {
  final ProfilePhotoService _service;
  final String userId;

  ProfileNotifier({required this.userId, required ProfilePhotoService service})
    : _service = service;

  String? _photoPath;
  String? _errorMessage;

  bool _isLoading = false;
  bool _disposed = false;

  String? get photoPath => _photoPath;

  String? get errorMessage => _errorMessage;

  bool get isLoading => _isLoading;

  bool get hasPhoto => _photoPath != null;

  Future<void> loadPhoto() async {
    if (_isLoading || _disposed) return;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      _photoPath = await _service.loadPhoto(userId);
    } catch (_) {
      _errorMessage = 'Unable to load the profile photo.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<ProfilePhotoStatus> changePhoto(ImageSource source) async {
    if (_isLoading || _disposed) {
      return ProfilePhotoStatus.cancelled;
    }

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      final result = await _service.pickPhoto(userId: userId, source: source);

      if (result.status == ProfilePhotoStatus.success) {
        _photoPath = result.path;
      }

      _errorMessage = result.message;

      return result.status;
    } catch (_) {
      _errorMessage = 'Unable to update the profile photo.';

      return ProfilePhotoStatus.failed;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> removePhoto() async {
    if (_isLoading || _disposed) return false;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      await _service.removePhoto(userId);

      _photoPath = null;

      return true;
    } catch (_) {
      _errorMessage = 'Unable to remove the profile photo.';

      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> openSettings() {
    return _service.openDeviceSettings();
  }

  void clearError() {
    if (_disposed) return;

    _errorMessage = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
