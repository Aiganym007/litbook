import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/features/free_books/models/free_book.dart';
import 'package:litbook/features/free_books/repositories/free_books_repository.dart';
import 'package:litbook/features/free_books/repositories/fake_free_books_repository.dart';
import 'package:litbook/features/free_books/state/free_books_notifier.dart';

class TestFreeBooksRepository implements FreeBooksRepository {
  @override
  Future<List<FreeBook>> searchBooks({
    String query = '',
    String language = 'en',
  }) async {
    return List.generate(
      130,
      (index) => FreeBook(
        id: index + 1,
        title: 'Book ${130 - index}',
        authors: ['Author'],
        languages: ['en'],
        copyright: false,
        downloadCount: 0,
      ),
    ).where((book) {
      return book.title.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }
}

void main() {
  late FreeBooksNotifier notifier;

  setUp(() {
    notifier = FreeBooksNotifier(TestFreeBooksRepository());
  });

  tearDown(() {
    notifier.dispose();
  });

  test('catalogue loads first 60 results', () async {
    await notifier.load();

    expect(notifier.status, FreeBooksStatus.loaded);
    expect(notifier.bookCount, 130);
    expect(notifier.books.length, 60);
    expect(notifier.hasMore, isTrue);
  });

  test('load more displays the next results', () async {
    await notifier.load();

    notifier.loadMore();

    expect(notifier.books.length, 120);

    notifier.loadMore();

    expect(notifier.books.length, 130);
    expect(notifier.hasMore, isFalse);
  });

  test('additional load more does not duplicate results', () async {
    await notifier.load();

    for (var i = 0; i < 5; i++) {
      notifier.loadMore();
    }

    expect(notifier.books.length, 130);

    expect(notifier.books.map((book) => book.id).toSet().length, 130);
  });

  test('new search resets pagination', () async {
    await notifier.load();

    notifier.loadMore();

    await notifier.load(query: 'Book 130');

    expect(notifier.books.length, 1);
    expect(notifier.hasMore, isFalse);
  });

  test('title sorting uses alphabetical order', () async {
    await notifier.load();

    notifier.setSort('title');

    final titles = notifier.books
        .map((book) => book.title.toLowerCase())
        .toList();

    final sorted = List<String>.of(titles)..sort();

    expect(titles, sorted);
  });

  test('unknown query returns empty results', () async {
    await notifier.load(query: 'nonexistent book');

    expect(notifier.status, FreeBooksStatus.loaded);
    expect(notifier.books, isEmpty);
  });

  test('fake repository filters language', () async {
    final repository = FakeFreeBooksRepository(delay: Duration.zero);

    final english = await repository.searchBooks(language: 'en');

    final russian = await repository.searchBooks(language: 'ru');

    expect(english, isNotEmpty);
    expect(russian, isEmpty);
  });

  test('failed request can be retried', () async {
    final repository = FakeFreeBooksRepository(delay: Duration.zero);

    final state = FreeBooksNotifier(repository);
    addTearDown(state.dispose);

    repository.failNext(const NoConnectionException());

    await state.load();

    expect(state.status, FreeBooksStatus.error);

    await state.refresh();

    expect(state.status, FreeBooksStatus.loaded);
    expect(state.books, isNotEmpty);
  });
}
