import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/features/library/models/local_epub_book.dart';

void main() {
  const book = LocalEpubBook(
    id: 'epub-1',
    title: 'Alice in Wonderland',
    fileName: 'alice.epub',
    currentChapter: 2,
    totalChapters: 10,
    fontSize: 18,
    bookmarks: [0, 2],
  );

  test('Calculates chapter progress', () {
    expect(book.progressPercent, 30);
  });

  test('Zero chapters gives zero progress', () {
    expect(book.copyWith(totalChapters: 0).progress, 0);
  });

  test('Final chapter gives 100 percent', () {
    expect(book.copyWith(currentChapter: 9).progressPercent, 100);
  });

  test('Progress cannot exceed 100 percent', () {
    expect(book.copyWith(currentChapter: 20).progressPercent, 100);
  });

  test('EPUB JSON round trip preserves data', () {
    final restored = LocalEpubBook.fromJson(book.toJson());

    expect(restored.toJson(), book.toJson());
  });

  test('Rejects incorrect font size type', () {
    expect(
      () => LocalEpubBook.fromJson({...book.toJson(), 'fontSize': 'large'}),
      throwsA(isA<TypeError>()),
    );
  });

  test('Font size update preserves original book', () {
    final updated = book.copyWith(fontSize: 24);

    expect(updated.fontSize, 24);
    expect(book.fontSize, 18);
  });

  test('Bookmarks update preserves original book', () {
    final updated = book.copyWith(bookmarks: [0, 2, 5]);

    expect(book.bookmarks, [0, 2]);
    expect(updated.bookmarks, [0, 2, 5]);
  });
}
