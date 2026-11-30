import 'package:flutter_test/flutter_test.dart';
import 'package:litbook/features/catalogue/models/book.dart';

void main() {
  final json = <String, dynamic>{
    'key': '/works/OL138052W',
    'title': 'Alice in Wonderland',
    'author_name': ['Lewis Carroll'],
    'cover_i': 10527843,
    'first_publish_year': 1865,
  };

  test('Book parses valid JSON', () {
    final book = Book.fromJson(json);

    expect(book.id, 'OL138052W');
    expect(book.title, 'Alice in Wonderland');
    expect(book.authorText, 'Lewis Carroll');
    expect(book.coverId, 10527843);
    expect(book.firstPublishYear, 1865);
  });

  test('Book JSON round trip preserves data', () {
    final book = Book.fromJson(json);
    final restored = Book.fromJson(book.toJson());

    expect(restored.toJson(), book.toJson());
  });

  test('Book rejects incorrect title type', () {
    expect(
      () => Book.fromJson({...json, 'title': 123}),
      throwsA(isA<TypeError>()),
    );
  });

  test('Book handles missing optional fields', () {
    final book = Book.fromJson({'key': '/works/OL138052W', 'title': 'Alice'});

    expect(book.coverId, isNull);
    expect(book.coverUrl, isNull);
    expect(book.firstPublishYear, isNull);
    expect(book.authorText, 'Unknown author');
  });

  test('Book converts numeric JSON values', () {
    final book = Book.fromJson({
      ...json,
      'first_publish_year': 1865.0,
      'cover_i': 10527843.0,
    });

    expect(book.firstPublishYear, 1865);
    expect(book.coverId, 10527843);
  });

  test('copyWith changes a copy without changing original', () {
    final original = Book.fromJson(json);
    final updated = original.copyWith(title: 'Alice');

    expect(original.title, 'Alice in Wonderland');
    expect(updated.title, 'Alice');
    expect(updated.id, original.id);
  });

  test('Book generates correct URLs', () {
    final book = Book.fromJson(json);

    expect(book.coverUrl, 'https://covers.openlibrary.org/b/id/10527843-M.jpg');

    expect(book.externalUrl, 'https://openlibrary.org/works/OL138052W');
  });
}
