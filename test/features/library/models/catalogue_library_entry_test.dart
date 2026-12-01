import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/features/catalogue/models/book.dart';
import 'package:litbook/features/library/models/catalogue_library_entry.dart';
import 'package:litbook/features/library/models/library_item.dart';

void main() {
  const book = Book(
    id: 'OL123W',
    title: 'Test Book',
    authors: ['Test Author'],
    firstPublishYear: 2020,
  );

  final item = LibraryItem(
    id: '1',
    bookKey: '/works/OL123W',
    title: 'Test Book',
    author: 'Test Author',
    status: 'reading',
    totalPages: 200,
    pagesRead: 80,
    rating: 4,
    notes: '',
    createdAt: DateTime.utc(2026, 1, 1),
  );

  test('Join combines catalogue data and reading progress', () {
    final result = CatalogueLibraryEntry.join([book], [item]);

    expect(result.length, 1);
    expect(result.single.book.title, 'Test Book');
    expect(result.single.book.firstPublishYear, 2020);
    expect(result.single.isInLibrary, isTrue);
    expect(result.single.readingStatus, 'Currently Reading');
    expect(result.single.progressPercent, 40);
    expect(result.single.libraryItem?.rating, 4);
  });

  test('Join normalizes book identifiers', () {
    final result = CatalogueLibraryEntry.join(
      [book],
      [item.copyWith(bookKey: 'OL123W')],
    );

    expect(result.single.isInLibrary, isTrue);
  });

  test('Catalogue book remains visible without a library record', () {
    final result = CatalogueLibraryEntry.join([book], []);

    expect(result.length, 1);
    expect(result.single.book.id, 'OL123W');
    expect(result.single.libraryItem, isNull);
    expect(result.single.isInLibrary, isFalse);
    expect(result.single.progressPercent, isNull);
  });

  test('Library record without a catalogue match is ignored', () {
    final result = CatalogueLibraryEntry.join(
      [book],
      [item.copyWith(bookKey: '/works/OTHER')],
    );

    expect(result.length, 1);
    expect(result.single.libraryItem, isNull);
  });

  test('Empty identifiers do not create false matches', () {
    final result = CatalogueLibraryEntry.join(
      [book.copyWith(id: '')],
      [item.copyWith(bookKey: '')],
    );

    expect(result.single.isInLibrary, isFalse);
  });
}
