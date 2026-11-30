import 'package:flutter/foundation.dart';

import '../models/local_epub_book.dart';
import '../models/reader_chapter.dart';
import 'epub_storage.dart';

class EpubLibraryNotifier extends ChangeNotifier {
  final EpubStorage _storage;

  EpubLibraryNotifier(this._storage);

  List<LocalEpubBook> _books = [];
  bool _busy = false;
  bool _disposed = false;
  String? _error;

  Future<void> _pendingSave = Future<void>.value();

  List<LocalEpubBook> get books => List.unmodifiable(_books);
  bool get busy => _busy;
  String? get error => _error;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _save() {
    final snapshot = List<LocalEpubBook>.of(_books);

    _pendingSave = _pendingSave.then<void>(
      (_) => _storage.saveBooks(snapshot),
      onError: (Object error, StackTrace stack) => _storage.saveBooks(snapshot),
    );

    return _pendingSave;
  }

  Future<void> _perform(
    Future<void> Function() action,
    String errorMessage,
  ) async {
    if (_busy || _disposed) return;

    _busy = true;
    _error = null;
    _notify();

    try {
      await action();
    } on Exception catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('EPUB ERROR: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
      _error = errorMessage;
    } on TypeError catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('EPUB TYPE ERROR: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
      _error = 'Invalid EPUB data.';
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> load() => _perform(() async {
    _books = await _storage.loadBooks();
  }, 'Could not load EPUB books.');

  Future<void> importEpub() => _perform(() async {
    final book = await _storage.importEpub();

    if (book != null) {
      _books = [..._books, book];
      await _save();
    }
  }, 'Could not import this EPUB.');

  LocalEpubBook? findBook(String id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }

    return null;
  }

  Future<List<ReaderChapter>> readChapters(LocalEpubBook book) {
    return _storage.readChapters(book);
  }

  Future<void> _replace(LocalEpubBook updated) async {
    _books = [
      for (final book in _books) book.id == updated.id ? updated : book,
    ];

    _notify();

    try {
      await _save();
      _error = null;
    } on Exception {
      _error = 'Could not save reading data.';
    }

    _notify();
  }

  Future<void> changeChapter(String id, int chapter) async {
    final book = findBook(id);

    if (book == null || book.totalChapters <= 0) return;

    await _replace(
      book.copyWith(
        currentChapter: chapter.clamp(0, book.totalChapters - 1).toInt(),
      ),
    );
  }

  Future<void> changeFontSize(String id, double size) async {
    final book = findBook(id);

    if (book == null) return;

    await _replace(book.copyWith(fontSize: size.clamp(12.0, 32.0).toDouble()));
  }

  Future<void> toggleBookmark(String id, int chapter) async {
    final book = findBook(id);

    if (book == null || chapter < 0 || chapter >= book.totalChapters) {
      return;
    }

    final bookmarks = [...book.bookmarks];

    if (bookmarks.contains(chapter)) {
      bookmarks.remove(chapter);
    } else {
      bookmarks.add(chapter);
      bookmarks.sort();
    }

    await _replace(book.copyWith(bookmarks: bookmarks));
  }

  Future<void> deleteBook(LocalEpubBook book) => _perform(() async {
    await _storage.deleteBook(book);

    _books = _books.where((item) => item.id != book.id).toList();

    await _save();
  }, 'Could not delete EPUB.');

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
