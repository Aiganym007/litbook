import '../../../core/api/api_exception.dart';
import '../models/author.dart';
import '../models/book.dart';
import '../models/book_details.dart';
import '../models/catalogue_result.dart';
import 'catalogue_repository.dart';

class FakeCatalogueRepository implements CatalogueRepository {
  ApiException? failure;

  FakeCatalogueRepository({this.failure});

  static const List<Book> _books = [
    Book(
      id: 'sample-1',
      title: 'Pride and Prejudice',
      authors: ['Jane Austen'],
      firstPublishYear: 1813,
    ),
    Book(
      id: 'sample-2',
      title: 'Alice in Wonderland',
      authors: ['Lewis Carroll'],
      firstPublishYear: 1865,
    ),
    Book(
      id: 'sample-3',
      title: 'Little Women',
      authors: ['Louisa May Alcott'],
      firstPublishYear: 1868,
    ),
    Book(
      id: 'sample-4',
      title: 'The Secret Garden',
      authors: ['Frances Hodgson Burnett'],
      firstPublishYear: 1911,
    ),
  ];

  void _checkFailure() {
    final error = failure;

    if (error != null) {
      throw error;
    }
  }

  @override
  Future<CatalogueResult> search({
    String query = '',
    String searchBy = 'all',
  }) async {
    _checkFailure();

    final normalized = query.trim().toLowerCase();

    final result = _books.where((book) {
      final title = book.title.toLowerCase();
      final author = book.authorText.toLowerCase();

      return switch (searchBy) {
        'title' => title.contains(normalized),
        'author' => author.contains(normalized),
        _ => title.contains(normalized) || author.contains(normalized),
      };
    }).toList();

    return CatalogueResult(books: List<Book>.unmodifiable(result));
  }

  @override
  Future<BookDetails> getById(String id) async {
    _checkFailure();

    for (final book in _books) {
      if (book.id == id) {
        return BookDetails(
          id: book.id,
          title: book.title,
          description: 'A classic book in the LitBook catalogue.',
          authors: const [Author(id: 'sample-author')],
          subjects: const ['Fiction', 'Classics'],
          covers: const [],
        );
      }
    }

    throw const NotFoundException();
  }
}
