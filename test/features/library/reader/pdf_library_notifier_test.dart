import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:litbook/features/library/models/local_pdf_book.dart';
import 'package:litbook/features/library/reader/pdf_storage.dart';
import 'package:litbook/features/library/reader/pdf_library_notifier.dart';

void main() {
  late PdfStorage storage;
  late PdfLibraryNotifier notifier;

  const book = LocalPdfBook(
    id: 'pdf-test',
    title: 'Test PDF',
    fileName: 'test.pdf',
    currentPage: 1,
    totalPages: 100,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    storage = PdfStorage();
    await storage.saveBooks([book]);

    notifier = PdfLibraryNotifier(storage);
    await notifier.load();
  });

  tearDown(() {
    notifier.dispose();
  });

  test('Loads saved PDF books', () {
    expect(notifier.books.length, 1);
    expect(notifier.books.first.title, 'Test PDF');
    expect(notifier.error, isNull);
  });

  test('Updates reading progress', () async {
    await notifier.updateProgress(book.id, currentPage: 25, totalPages: 100);

    expect(notifier.findBook(book.id)?.progressPercent, 25);
  });

  test('Reading page cannot exceed total pages', () async {
    await notifier.updateProgress(book.id, currentPage: 150, totalPages: 100);

    expect(notifier.findBook(book.id)?.currentPage, 100);
  });

  test('Reading page cannot be below one', () async {
    await notifier.updateProgress(book.id, currentPage: -5, totalPages: 100);

    expect(notifier.findBook(book.id)?.currentPage, 1);
  });

  test('Adds and removes a bookmark', () async {
    await notifier.toggleBookmark(book.id, 10);

    expect(notifier.findBook(book.id)?.bookmarks, [10]);

    await notifier.toggleBookmark(book.id, 10);

    expect(notifier.findBook(book.id)?.bookmarks, isEmpty);
  });

  test('Rejects invalid bookmark pages', () async {
    await notifier.toggleBookmark(book.id, 0);
    await notifier.toggleBookmark(book.id, 101);

    expect(notifier.findBook(book.id)?.bookmarks, isEmpty);
  });

  test('Restores saved progress and bookmarks', () async {
    await notifier.updateProgress(book.id, currentPage: 45, totalPages: 100);

    await notifier.toggleBookmark(book.id, 45);

    final restored = PdfLibraryNotifier(storage);
    addTearDown(restored.dispose);

    await restored.load();

    expect(restored.findBook(book.id)?.currentPage, 45);

    expect(restored.findBook(book.id)?.bookmarks, [45]);
  });
}
