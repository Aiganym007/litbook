import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/features/library/models/library_item.dart';
import 'package:litbook/features/library/repositories/fake_library_repository.dart';
import 'package:litbook/features/library/state/library_notifier.dart';

void main() {
  late FakeLibraryRepository repository;
  late LibraryNotifier notifier;

  final book = LibraryItem(
    id: '',
    bookKey: '/works/OL82563W',
    title: 'Harry Potter',
    author: 'J. K. Rowling',
    status: 'reading',
    totalPages: 300,
    pagesRead: 100,
    notes: '',
    createdAt: DateTime.utc(2026, 1, 1),
  );

  setUp(() {
    repository = FakeLibraryRepository(initialItems: [], delay: Duration.zero);

    notifier = LibraryNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  test('Successful create adds the server item', () async {
    await notifier.load();

    final saved = await notifier.addItem(book);

    expect(saved, isNotNull);
    expect(saved?.id, isNotEmpty);
    expect(notifier.itemCount, 1);
    expect(notifier.items.single.id, saved?.id);
  });

  test('Duplicate book cannot be added twice', () async {
    await notifier.load();

    await notifier.addItem(book);

    final duplicate = await notifier.addItem(book);

    expect(duplicate, isNull);
    expect(notifier.itemCount, 1);
    expect(notifier.errorMessage, contains('already in your library'));
  });

  test('Normalized book key prevents duplicates', () async {
    await notifier.load();

    await notifier.addItem(book);

    final duplicate = await notifier.addItem(
      book.copyWith(bookKey: 'OL82563W'),
    );

    expect(duplicate, isNull);
    expect(notifier.itemCount, 1);
  });

  test('Manual books without catalogue keys can coexist', () async {
    await notifier.load();

    await notifier.addItem(book.copyWith(bookKey: '', title: 'Manual Book A'));

    await notifier.addItem(book.copyWith(bookKey: '', title: 'Manual Book B'));

    expect(notifier.itemCount, 2);
  });

  test('Reading status filter returns matching books', () async {
    await notifier.load();

    await notifier.addItem(book);

    await notifier.addItem(
      book.copyWith(
        bookKey: '/works/OL82537W',
        status: 'planned',
        pagesRead: 0,
      ),
    );

    notifier.setFilter('reading');

    expect(notifier.filteredItems, hasLength(1));
    expect(notifier.filteredItems.single.status, 'reading');

    notifier.setFilter('planned');

    expect(notifier.filteredItems, hasLength(1));
    expect(notifier.filteredItems.single.status, 'planned');

    notifier.setFilter('all');

    expect(notifier.filteredItems, hasLength(2));
  });

  test('Invalid filter does not change selected filter', () {
    notifier.setFilter('reading');
    notifier.setFilter('invalid');

    expect(notifier.filter, 'reading');
  });

  test('Successful update changes reading progress', () async {
    await notifier.load();

    await notifier.addItem(book);

    final original = notifier.items.single;

    final saved = await notifier.updateItem(original.copyWith(pagesRead: 150));

    expect(saved, isNotNull);
    expect(notifier.items.single.pagesRead, 150);
    expect(notifier.items.single.progressPercent, 50);
    expect(notifier.itemCount, 1);
  });

  test('Successful delete removes the book', () async {
    await notifier.load();

    await notifier.addItem(book);

    final deleted = await notifier.deleteItem(notifier.items.single.id);

    expect(deleted, isTrue);
    expect(notifier.items, isEmpty);
  });

  test('Double submit does not create duplicate records', () async {
    await notifier.load();

    final first = notifier.addItem(book);

    final second = await notifier.addItem(book);

    expect(second, isNull);
    expect(await first, isNotNull);
    expect(notifier.itemCount, 1);
    expect(notifier.isSaving, isFalse);
  });

  test('Library items cannot be modified externally', () async {
    await notifier.load();

    await notifier.addItem(book);

    expect(() => notifier.items.clear(), throwsUnsupportedError);

    expect(notifier.itemCount, 1);
  });
}
