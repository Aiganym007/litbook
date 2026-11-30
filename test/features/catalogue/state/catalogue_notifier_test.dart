import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/features/catalogue/repositories/fake_catalogue_repository.dart';
import 'package:litbook/features/catalogue/state/catalogue_notifier.dart';

void main() {
  late FakeCatalogueRepository repository;
  late CatalogueNotifier notifier;

  setUp(() {
    repository = FakeCatalogueRepository();
    notifier = CatalogueNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  test('Loads catalogue successfully', () async {
    await notifier.load();

    expect(notifier.books.length, 4);
    expect(notifier.count, 4);
    expect(notifier.loading, isFalse);
    expect(notifier.error, isNull);
  });

  test('Loading state changes during request', () async {
    final request = notifier.load();

    expect(notifier.loading, isTrue);

    await request;

    expect(notifier.loading, isFalse);
  });

  test('Searches books by title', () async {
    await notifier.load(query: 'Alice', searchBy: 'title');

    expect(notifier.books.length, 1);
    expect(notifier.books.first.title, 'Alice in Wonderland');
  });

  test('Searches books by author', () async {
    await notifier.load(query: 'Jane Austen', searchBy: 'author');

    expect(notifier.books.length, 1);
    expect(notifier.books.first.title, 'Pride and Prejudice');
  });

  test('Search is case insensitive', () async {
    await notifier.load(query: 'ALICE');

    expect(notifier.books.length, 1);
  });

  test('Unknown search returns empty list', () async {
    await notifier.load(query: 'zzzzzzzzzzzz');

    expect(notifier.books, isEmpty);
    expect(notifier.error, isNull);
    expect(notifier.loading, isFalse);
  });

  test('Handles no connection error', () async {
    repository.failure = const NoConnectionException();

    await notifier.load();

    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.books, isEmpty);
    expect(notifier.loading, isFalse);
  });

  test('Handles server error', () async {
    repository.failure = const ServerException(500);

    await notifier.load();

    expect(notifier.error, isA<ServerException>());
    expect(notifier.books, isEmpty);
    expect(notifier.loading, isFalse);
  });

  test('Retry restores catalogue after failure', () async {
    repository.failure = const NoConnectionException();

    await notifier.load();

    expect(notifier.error, isNotNull);

    repository.failure = null;

    await notifier.refresh();

    expect(notifier.books.length, 4);
    expect(notifier.error, isNull);
  });

  test('Refresh preserves search parameters', () async {
    await notifier.load(query: 'Alice', searchBy: 'title');

    await notifier.refresh();

    expect(notifier.query, 'Alice');
    expect(notifier.searchBy, 'title');
    expect(notifier.books.length, 1);
  });
}
