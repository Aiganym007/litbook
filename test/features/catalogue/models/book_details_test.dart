import 'package:flutter_test/flutter_test.dart';
import 'package:litbook/features/catalogue/models/book_details.dart';

void main() {
  final json = <String, dynamic>{
    'key': '/works/OL138052W',
    'title': 'Alice in Wonderland',
    'description': 'A classic fantasy novel.',
    'authors': [
      {
        'author': {'key': '/authors/OL22098A'},
      },
    ],
    'subjects': ['Fantasy', 'Fiction'],
    'covers': [10527843],
  };

  test('BookDetails parses valid JSON', () {
    final details = BookDetails.fromJson(json);

    expect(details.title, 'Alice in Wonderland');
    expect(details.description, 'A classic fantasy novel.');
    expect(details.authors.first.id, 'OL22098A');
    expect(details.subjects.length, 2);
    expect(details.covers.first, 10527843);
  });

  test('BookDetails parses object description', () {
    final details = BookDetails.fromJson({
      ...json,
      'description': {
        'type': '/type/text',
        'value': 'A different description.',
      },
    });

    expect(details.description, 'A different description.');
  });

  test('BookDetails rejects invalid description type', () {
    expect(
      () => BookDetails.fromJson({...json, 'description': 123}),
      throwsA(isA<FormatException>()),
    );
  });

  test('BookDetails rejects invalid nested author', () {
    expect(
      () => BookDetails.fromJson({
        ...json,
        'authors': [123],
      }),
      throwsA(isA<TypeError>()),
    );
  });

  test('BookDetails JSON round trip preserves data', () {
    final details = BookDetails.fromJson(json);
    final restored = BookDetails.fromJson(details.toJson());

    expect(restored.toJson(), details.toJson());
  });
}
