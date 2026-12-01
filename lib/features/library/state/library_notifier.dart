import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../models/library_item.dart';
import '../repositories/library_repository.dart';

enum LibraryStatus {
  initial,
  loading,
  loaded,
  error,
}

class LibraryNotifier extends ChangeNotifier {
  final LibraryRepository _repository;

  LibraryNotifier(this._repository);

  LibraryStatus _status = LibraryStatus.initial;

  List<LibraryItem> _items = [];

  String _filter = 'all';

  String? _errorMessage;
  ApiException? _error;
  bool _isSaving = false;
  bool _disposed = false;

  int _requestId = 0;

  LibraryStatus get status => _status;

  String get filter => _filter;

  String? get errorMessage => _errorMessage;
  ApiException? get error => _error;
  bool get isLoading =>
      _status == LibraryStatus.loading;

  bool get isSaving => _isSaving;

  List<LibraryItem> get items =>
      List.unmodifiable(_items);

  int get itemCount => _items.length;

  List<LibraryItem> get filteredItems {
    if (_filter == 'all') {
      return List.unmodifiable(_items);
    }

    return List.unmodifiable(
      _items.where(
            (item) => item.status == _filter,
      ),
    );
  }

  void setFilter(String value) {
    if (_disposed) return;

    if (value != 'all' &&
        !LibraryItem.statuses.contains(value)) {
      return;
    }

    if (_filter == value) return;

    _filter = value;
    _notify();
  }

  String _message(ApiException error) {
    return switch (error) {
      NoConnectionException() =>
      'No internet connection. Please try again.',
      UnauthorizedException() =>
      'Your session is not authorized.',
      NotFoundException() =>
      'The requested library item was not found.',
      ClientException() =>
      'The request could not be completed.',
      ServerException() =>
      'Server error. Please try again later.',
      BadResponseException() =>
      'The server returned invalid library data.',
    };
  }

  Future<void> load() async {
    if (_disposed || _isSaving) return;

    final requestId = ++_requestId;

    _status = LibraryStatus.loading;
    _errorMessage = null;
    _error = null;
    _notify();

    try {
      final result = await _repository.getAll();

      if (_disposed || requestId != _requestId) {
        return;
      }

      _items = List.of(result);
      _status = LibraryStatus.loaded;
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) {
        return;
      }

      _status = LibraryStatus.error;
      _error = error;
      _errorMessage = _message(error);
    } catch (_) {
      if (_disposed || requestId != _requestId) {
        return;
      }

      _status = LibraryStatus.error;
      _error = const BadResponseException(
        'Unable to load your library.',
      );
      _errorMessage = 'Unable to load your library.';
    } finally {
      if (requestId == _requestId) {
        _notify();
      }
    }
  }

  Future<void> refresh() => load();

  Future<LibraryItem?> addItem(
      LibraryItem item,
      ) async {
    if (_disposed || _isSaving || isLoading) {
      return null;
    }

    if (item.bookKey.isNotEmpty &&
        _items.any(
              (existing) =>
          existing.bookKey == item.bookKey,
        )) {
      _errorMessage =
      'This book is already in your library.';
      _notify();
      return null;
    }

    _isSaving = true;
    _errorMessage = null;
    _notify();

    try {
      final saved = await _repository.create(item);

      if (_disposed) return null;

      _items = [..._items, saved];
      _status = LibraryStatus.loaded;

      return saved;
    } on ApiException catch (error) {
      _errorMessage = _message(error);
      return null;
    } catch (_) {
      _errorMessage = 'Unable to add the book.';
      return null;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  Future<LibraryItem?> updateItem(
      LibraryItem item,
      ) async {
    if (_disposed || _isSaving || isLoading) {
      return null;
    }

    if (item.bookKey.isNotEmpty &&
        _items.any(
              (existing) =>
          existing.id != item.id &&
              existing.bookKey == item.bookKey,
        )) {
      _errorMessage =
      'This book is already in your library.';
      _notify();
      return null;
    }

    _isSaving = true;
    _errorMessage = null;
    _notify();

    try {
      final saved = await _repository.update(item);

      if (_disposed) return null;

      _items = [
        for (final existing in _items)
          if (existing.id == item.id)
            saved
          else
            existing,
      ];

      _status = LibraryStatus.loaded;

      return saved;
    } on ApiException catch (error) {
      _errorMessage = _message(error);
      return null;
    } catch (_) {
      _errorMessage = 'Unable to update the book.';
      return null;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  Future<bool> deleteItem(String id) async {
    if (_disposed || _isSaving || isLoading) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    _notify();

    try {
      await _repository.delete(id);

      if (_disposed) return false;

      _items = _items
          .where((item) => item.id != id)
          .toList();

      _status = LibraryStatus.loaded;

      return true;
    } on ApiException catch (error) {
      _errorMessage = _message(error);
      return false;
    } catch (_) {
      _errorMessage = 'Unable to delete the book.';
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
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
    _requestId++;
    super.dispose();
  }
}