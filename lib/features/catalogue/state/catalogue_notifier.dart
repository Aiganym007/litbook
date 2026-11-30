import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../models/book.dart';
import '../models/book_details.dart';
import '../repositories/catalogue_repository.dart';

class CatalogueNotifier extends ChangeNotifier {
  final CatalogueRepository _repository;

  CatalogueNotifier(this._repository);

  List<Book> _books = [];
  bool _loading = false;
  bool _isStale = false;
  bool _disposed = false;
  ApiException? _error;
  String _query = '';
  String _searchBy = 'all';
  int _requestId = 0;

  List<Book> get books => List.unmodifiable(_books);
  bool get loading => _loading;
  bool get isStale => _isStale;
  ApiException? get error => _error;
  String get query => _query;
  String get searchBy => _searchBy;
  int get count => _books.length;

  Future<void> load({String? query, String? searchBy}) async {
    if (_disposed) return;

    final requestId = ++_requestId;

    _query = query ?? _query;
    _searchBy = searchBy ?? _searchBy;
    _loading = true;
    _error = null;
    _isStale = false;

    notifyListeners();

    try {
      final result = await _repository.search(
        query: _query,
        searchBy: _searchBy,
      );

      if (_disposed || requestId != _requestId) return;

      _books = result.books;
      _isStale = result.isStale;
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) return;

      _error = error;
      _books = [];
    } finally {
      if (!_disposed && requestId == _requestId) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> refresh() => load();

  Future<BookDetails> getDetails(String id) {
    return _repository.getById(id);
  }

  @override
  void dispose() {
    _disposed = true;
    _requestId++;
    super.dispose();
  }
}
