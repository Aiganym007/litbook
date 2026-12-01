import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:litbook/features/library/models/local_epub_book.dart';
import 'package:litbook/features/library/reader/epub_storage.dart';
import 'package:litbook/features/library/reader/pdf_storage.dart';
import 'package:litbook/features/library/reader/reader_account_scope.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final firstScope = ReaderAccountScope.forUser('user-one');
  final secondScope = ReaderAccountScope.forUser('user-two');

  const book = LocalEpubBook(
    id: 'gutenberg_1342',
    title: 'Pride and Prejudice',
    fileName: 'gutenberg_1342.epub',
    currentChapter: 3,
    totalChapters: 61,
    characterOffset: 250,
    readCharacters: 5000,
    totalCharacters: 100000,
    bookmarks: [1, 3],
  );

  test('different users have different storage scopes', () {
    expect(firstScope, isNot(secondScope));
  });

  test('same user receives a stable storage scope', () {
    expect(ReaderAccountScope.forUser('user-one'), firstScope);
  });

  test('EPUB library is isolated between accounts', () async {
    final first = EpubStorage(accountScope: firstScope);
    final second = EpubStorage(accountScope: secondScope);

    await first.saveBooks([book]);

    expect(await first.loadBooks(), hasLength(1));
    expect(await second.loadBooks(), isEmpty);
  });

  test('reading position and bookmarks are restored', () async {
    final storage = EpubStorage(accountScope: firstScope);

    await storage.saveBooks([book]);

    final restored = await EpubStorage(accountScope: firstScope).loadBooks();

    expect(restored.single.currentChapter, 3);
    expect(restored.single.characterOffset, 250);
    expect(restored.single.bookmarks, [1, 3]);
    expect(restored.single.progress, closeTo(0.05, 0.001));
  });

  test('clearing one EPUB library does not affect another', () async {
    final first = EpubStorage(accountScope: firstScope);
    final second = EpubStorage(accountScope: secondScope);

    await first.saveBooks([book]);
    await second.saveBooks([book]);

    await second.saveBooks([]);

    expect(await first.loadBooks(), hasLength(1));
    expect(await second.loadBooks(), isEmpty);
  });

  test('PDF metadata uses account-specific storage keys', () async {
    await PdfStorage(accountScope: firstScope).saveBooks([]);

    await PdfStorage(accountScope: secondScope).saveBooks([]);

    final preferences = await SharedPreferences.getInstance();

    expect(preferences.containsKey('local_pdf_books_$firstScope'), isTrue);

    expect(preferences.containsKey('local_pdf_books_$secondScope'), isTrue);

    expect(preferences.containsKey('local_pdf_books'), isFalse);
  });
}
