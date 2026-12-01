import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/features/library/models/library_item.dart';
import 'package:litbook/features/library/repositories/fake_library_repository.dart';
import 'package:litbook/features/library/state/library_notifier.dart';

void main() {
  late FakeLibraryRepository repository;
  late LibraryNotifier notifier;

  final newBook = LibraryItem(
    id: '',
    bookKey: '/works/NEWBOOK',
    title: 'New Test Book',
    author: 'Test Author',
    status: 'planned',
    totalPages: 200,
    pagesRead: 0,
    notes: '',
    createdAt: DateTime.utc(2026, 1, 1),
  );

  setUp(() {
    repository = FakeLibraryRepository(delay: Duration.zero);

    notifier = LibraryNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  test('Initial offline load exposes connection error', () async {
    repository.failNext(const NoConnectionException());

    await notifier.load();

    expect(notifier.status, LibraryStatus.error);
    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.items, isEmpty);
    expect(notifier.isLoading, isFalse);

    final saved = await notifier.addItem(newBook);
    expect(saved, isNull);
  });

  test('Offline refresh reports error instead of successful load', () async {
    await notifier.load();

    expect(notifier.status, LibraryStatus.loaded);

    repository.failNext(const NoConnectionException());

    await notifier.refresh();

    expect(notifier.status, LibraryStatus.error);
    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.isLoading, isFalse);
  });

  test('Retry restores library after connection failure', () async {
    repository.failNext(const NoConnectionException());

    await notifier.load();

    expect(notifier.status, LibraryStatus.error);

    await notifier.refresh();

    expect(notifier.status, LibraryStatus.loaded);
    expect(notifier.error, isNull);
    expect(notifier.items, isNotEmpty);
  });

  test('Failed create does not add an unsaved book', () async {
    await notifier.load();

    final previousCount = notifier.itemCount;

    repository.failNext(const NoConnectionException());

    final saved = await notifier.addItem(newBook);

    expect(saved, isNull);
    expect(notifier.itemCount, previousCount);
    expect(notifier.containsBook(newBook.bookKey), isFalse);
    expect(notifier.isSaving, isFalse);
    expect(notifier.errorMessage, contains('No internet'));
  });

  test('Failed update preserves original reading progress', () async {
    await notifier.load();

    final original = notifier.items.first;
    final updated = original.copyWith(pagesRead: 150);

    repository.failNext(const ServerException(503));

    final saved = await notifier.updateItem(updated);

    expect(saved, isNull);
    expect(notifier.items.first.pagesRead, original.pagesRead);
    expect(notifier.errorMessage, contains('503'));
    expect(notifier.isSaving, isFalse);
  });

  test('Failed delete keeps the original book', () async {
    await notifier.load();

    final original = notifier.items.first;
    final previousCount = notifier.itemCount;

    repository.failNext(const NoConnectionException());

    final deleted = await notifier.deleteItem(original.id);

    expect(deleted, isFalse);
    expect(notifier.itemCount, previousCount);
    expect(notifier.items.any((item) => item.id == original.id), isTrue);
    expect(notifier.isSaving, isFalse);
  });
}
