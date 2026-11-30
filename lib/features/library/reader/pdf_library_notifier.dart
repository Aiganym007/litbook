import 'package:flutter/foundation.dart';

import '../models/local_pdf_book.dart';
import 'pdf_storage.dart';

class PdfLibraryNotifier extends ChangeNotifier {
  final PdfStorage _storage;

  PdfLibraryNotifier(this._storage);

  List<LocalPdfBook> _books = [];
  bool _loading = false;
  bool _busy = false;
  bool _disposed = false;
  String? _error;
  Future<void> _pendingSave = Future<void>.value();

  List<LocalPdfBook> get books => List<LocalPdfBook>.unmodifiable(_books);

  bool get loading => _loading;
  bool get busy => _busy;
  String? get error => _error;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _save() {
    final snapshot = List<LocalPdfBook>.of(_books);

    _pendingSave = _pendingSave.then<void>(
      (_) => _storage.saveBooks(snapshot),
      onError: (Object error, StackTrace stack) => _storage.saveBooks(snapshot),
    );

    return _pendingSave;
  }

  Future<void> load() async {
    if (_loading || _busy) return;

    _loading = true;
    _error = null;
    _notify();

    try {
      _books = await _storage.loadBooks();
    } on Exception {
      _error = 'Could not load saved books.';
    } on TypeError {
      _error = 'Saved book data is invalid.';
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> importPdf() async {
    if (_busy || _loading) return;

    _busy = true;
    _error = null;
    _notify();

    try {
      final book = await _storage.importPdf();

      if (book != null) {
        _books = [..._books, book];
        await _save();
      }
    } on Exception {
      _error = 'Could not import PDF.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  LocalPdfBook? findBook(String id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }

    return null;
  }

  Future<String> getPath(LocalPdfBook book) {
    return _storage.getPath(book);
  }

  Future<void> updateProgress(
    String id, {
    required int currentPage,
    required int totalPages,
  }) async {
    final book = findBook(id);

    if (book == null || totalPages <= 0) return;

    final updated = book.copyWith(
      currentPage: currentPage.clamp(1, totalPages).toInt(),
      totalPages: totalPages,
    );

    await _replace(updated);
  }

  Future<void> toggleBookmark(String id, int page) async {
    final book = findBook(id);

    if (book == null || page < 1 || page > book.totalPages) {
      return;
    }

    final bookmarks = [...book.bookmarks];

    if (bookmarks.contains(page)) {
      bookmarks.remove(page);
    } else {
      bookmarks.add(page);
      bookmarks.sort();
    }

    await _replace(book.copyWith(bookmarks: bookmarks));
  }

  Future<void> _replace(LocalPdfBook updated) async {
    _books = [
      for (final book in _books) book.id == updated.id ? updated : book,
    ];

    _notify();

    try {
      await _save();
    } on Exception {
      _error = 'Could not save reading progress.';
      _notify();
    }
  }

  Future<void> deleteBook(LocalPdfBook book) async {
    if (_busy || _loading) return;

    _busy = true;
    _error = null;
    _notify();

    try {
      await _storage.deleteBook(book);

      _books = _books.where((item) => item.id != book.id).toList();

      await _save();
    } on Exception {
      _error = 'Could not delete the book.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
