import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:litbook/features/library/models/local_epub_book.dart';
import 'package:litbook/features/library/reader/epub_storage.dart';
import 'package:litbook/features/library/reader/epub_library_notifier.dart';

void main() {
  late EpubStorage storage;
  late EpubLibraryNotifier notifier;

  const book = LocalEpubBook(
    id: 'epub-test',
    title: 'Test EPUB',
    fileName: 'test.epub',
    totalChapters: 10,
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    storage = EpubStorage();
    await storage.saveBooks([book]);

    notifier = EpubLibraryNotifier(storage);
    await notifier.load();
  });

  tearDown(() {
    notifier.dispose();
  });

  test('Loads saved EPUB books', () {
    expect(notifier.books.length, 1);
    expect(notifier.books.first.title, 'Test EPUB');
    expect(notifier.error, isNull);
  });

  test('Updates current chapter', () async {
    await notifier.changeChapter(book.id, 4);

    expect(notifier.findBook(book.id)?.currentChapter, 4);

    expect(notifier.findBook(book.id)?.progressPercent, 50);
  });

  test('Chapter cannot exceed available chapters', () async {
    await notifier.changeChapter(book.id, 50);

    expect(notifier.findBook(book.id)?.currentChapter, 9);
  });

  test('Chapter cannot be negative', () async {
    await notifier.changeChapter(book.id, -5);

    expect(notifier.findBook(book.id)?.currentChapter, 0);
  });

  test('Font size can be changed', () async {
    await notifier.changeFontSize(book.id, 24);

    expect(notifier.findBook(book.id)?.fontSize, 24);
  });

  test('Font size stays within allowed limits', () async {
    await notifier.changeFontSize(book.id, 100);

    expect(notifier.findBook(book.id)?.fontSize, 32);

    await notifier.changeFontSize(book.id, 2);

    expect(notifier.findBook(book.id)?.fontSize, 12);
  });

  test('Adds and removes EPUB bookmarks', () async {
    await notifier.toggleBookmark(book.id, 3);

    expect(notifier.findBook(book.id)?.bookmarks, [3]);

    await notifier.toggleBookmark(book.id, 3);

    expect(notifier.findBook(book.id)?.bookmarks, isEmpty);
  });

  test('Rejects invalid chapter bookmarks', () async {
    await notifier.toggleBookmark(book.id, -1);
    await notifier.toggleBookmark(book.id, 10);

    expect(notifier.findBook(book.id)?.bookmarks, isEmpty);
  });

  test('Restores chapter font size and bookmarks', () async {
    await notifier.changeChapter(book.id, 5);
    await notifier.changeFontSize(book.id, 26);
    await notifier.toggleBookmark(book.id, 5);

    final restored = EpubLibraryNotifier(storage);
    addTearDown(restored.dispose);

    await restored.load();

    final restoredBook = restored.findBook(book.id);

    expect(restoredBook?.currentChapter, 5);
    expect(restoredBook?.fontSize, 26);
    expect(restoredBook?.bookmarks, [5]);
  });
}
