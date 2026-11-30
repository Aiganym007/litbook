import 'package:flutter_test/flutter_test.dart';
import 'package:litbook/features/library/models/local_pdf_book.dart';

void main() {
  const book = LocalPdfBook(
    id: 'pdf-1',
    title: 'Sample Book',
    fileName: 'sample.pdf',
    currentPage: 25,
    totalPages: 100,
    bookmarks: [5, 20],
  );

  test('Calculates reading progress', () {
    expect(book.progress, 0.25);
    expect(book.progressPercent, 25);
  });

  test('Unread document has zero progress', () {
    final unread = book.copyWith(totalPages: 0);

    expect(unread.progress, 0);
  });

  test('Progress cannot exceed 100 percent', () {
    final updated = book.copyWith(currentPage: 120);

    expect(updated.progress, 1);
    expect(updated.progressPercent, 100);
  });

  test('Detects completed books', () {
    expect(book.isFinished, isFalse);

    final completed = book.copyWith(currentPage: 100);

    expect(completed.isFinished, isTrue);
  });

  test('Preserves PDF information in JSON round trip', () {
    final restored = LocalPdfBook.fromJson(book.toJson());

    expect(restored.toJson(), book.toJson());
  });

  test('Rejects incorrect page type', () {
    expect(
      () => LocalPdfBook.fromJson({...book.toJson(), 'currentPage': 'wrong'}),
      throwsA(isA<TypeError>()),
    );
  });

  test('Updates bookmarks without changing original book', () {
    final updated = book.copyWith(bookmarks: [5, 20, 25]);

    expect(book.bookmarks, [5, 20]);
    expect(updated.bookmarks, [5, 20, 25]);
  });
}
