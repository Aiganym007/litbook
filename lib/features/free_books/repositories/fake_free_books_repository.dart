import '../../../core/api/api_exception.dart';
import '../models/free_book.dart';
import 'free_books_repository.dart';

class FakeFreeBooksRepository implements FreeBooksRepository {
  final Duration delay;

  ApiException? _nextFailure;

  FakeFreeBooksRepository({this.delay = const Duration(milliseconds: 300)});

  static const books = [
    FreeBook(
      id: 1342,
      title: 'Pride and Prejudice',
      authors: ['Jane Austen'],
      languages: ['en'],
      copyright: false,
      epubUrl: 'https://example.com/1342.epub',
      downloadCount: 5000,
    ),
    FreeBook(
      id: 84,
      title: 'Frankenstein',
      authors: ['Mary Shelley'],
      languages: ['en'],
      copyright: false,
      epubUrl: 'https://example.com/84.epub',
      downloadCount: 4000,
    ),
    FreeBook(
      id: 345,
      title: 'Dracula',
      authors: ['Bram Stoker'],
      languages: ['en'],
      copyright: false,
      epubUrl: 'https://example.com/345.epub',
      downloadCount: 3000,
    ),
  ];

  void failNext(ApiException error) {
    _nextFailure = error;
  }

  @override
  Future<List<FreeBook>> searchBooks({
    String query = '',
    String language = 'en',
  }) async {
    await Future<void>.delayed(delay);

    final failure = _nextFailure;
    _nextFailure = null;

    if (failure != null) {
      throw failure;
    }

    final normalized = query.trim().toLowerCase();

    return List.unmodifiable(
      books.where((book) {
        return book.languages.contains(language) &&
            (book.title.toLowerCase().contains(normalized) ||
                book.authorLabel.toLowerCase().contains(normalized));
      }),
    );
  }
}
