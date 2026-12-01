import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../models/free_book.dart';
import '../repositories/free_books_repository.dart';

enum FreeBooksStatus { initial, loading, loaded, error }

class FreeBooksNotifier extends ChangeNotifier {
  final FreeBooksRepository _repository;

  FreeBooksNotifier(this._repository);

  static const _pageSize = 60;

  FreeBooksStatus _status = FreeBooksStatus.initial;
  List<FreeBook> _books = [];
  ApiException? _error;

  String _query = '';
  String _language = 'en';
  String _sort = 'catalogue';

  int _visibleCount = _pageSize;
  int _requestId = 0;

  bool _disposed = false;

  FreeBooksStatus get status => _status;

  List<FreeBook> get books => List.unmodifiable(_books.take(_visibleCount));

  ApiException? get error => _error;

  String get query => _query;
  String get language => _language;
  String get sort => _sort;

  int get bookCount => _books.length;

  bool get hasMore => _visibleCount < _books.length;

  bool get isLoading => _status == FreeBooksStatus.loading;

  void loadMore() {
    if (_disposed ||
        isLoading ||
        _status != FreeBooksStatus.loaded ||
        !hasMore) {
      return;
    }

    _visibleCount += _pageSize;

    _notify();
  }

  void _sortBooks() {
    switch (_sort) {
      case 'title':
        _books.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;

      case 'author':
        _books.sort(
          (a, b) => a.authorLabel.toLowerCase().compareTo(
            b.authorLabel.toLowerCase(),
          ),
        );
        break;

      default:
        _books.sort((a, b) => a.id.compareTo(b.id));
    }
  }

  void setSort(String value) {
    if (_disposed || !['catalogue', 'title', 'author'].contains(value)) {
      return;
    }

    _sort = value;
    _visibleCount = _pageSize;

    _sortBooks();
    _notify();
  }

  Future<void> load({String? query, String? language}) async {
    if (_disposed) return;

    final requestId = ++_requestId;

    _query = query?.trim() ?? _query;
    _language = language ?? _language;

    _visibleCount = _pageSize;
    _status = FreeBooksStatus.loading;
    _error = null;

    _notify();

    try {
      final result = await _repository.searchBooks(
        query: _query,
        language: _language,
      );

      if (_disposed || requestId != _requestId) return;

      _books = List.of(result);
      _sortBooks();

      _status = FreeBooksStatus.loaded;
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) return;

      _books = [];
      _error = error;
      _status = FreeBooksStatus.error;
    } catch (error) {
      if (_disposed || requestId != _requestId) return;

      if (kDebugMode) {
        debugPrint('Free books error: ${error.runtimeType}');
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
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _requestId++;

    super.dispose();
  }
}
