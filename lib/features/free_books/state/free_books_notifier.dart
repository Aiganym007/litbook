import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../models/free_book.dart';
import '../repositories/free_books_repository.dart';

enum FreeBooksStatus { initial, loading, loaded, error }

class FreeBooksNotifier extends ChangeNotifier {
  final FreeBooksRepository _repository;

  FreeBooksNotifier(this._repository);

  FreeBooksStatus _status = FreeBooksStatus.initial;
  List<FreeBook> _books = [];
  ApiException? _error;

  String _query = '';
  String _language = 'en';

  int _requestId = 0;
  bool _disposed = false;

  FreeBooksStatus get status => _status;
  List<FreeBook> get books => List.unmodifiable(_books);
  ApiException? get error => _error;
  String get query => _query;
  String get language => _language;
  int get bookCount => _books.length;

  bool get isLoading => _status == FreeBooksStatus.loading;

  Future<void> load({String? query, String? language}) async {
    if (_disposed) return;

    final requestId = ++_requestId;

    _query = query?.trim() ?? _query;
    _language = language ?? _language;

    _status = FreeBooksStatus.loading;
    _error = null;

    _notify();

    try {
      final result = await _repository.searchBooks(
        query: _query,
        language: _language,
      );

      if (_disposed || requestId != _requestId) return;

      _books = result;
      _status = FreeBooksStatus.loaded;
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) return;

      _books = [];
      _error = error;
      _status = FreeBooksStatus.error;
    } catch (error) {
      if (_disposed || requestId != _requestId) return;

      if (kDebugMode) {
        debugPrint('Unable to load free books: ${error.runtimeType}');
      }

      _books = [];
      _error = const BadResponseException();
      _status = FreeBooksStatus.error;
    } finally {
      if (requestId == _requestId) {
        _notify();
      }
    }
  }

  Future<void> refresh() => load();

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
