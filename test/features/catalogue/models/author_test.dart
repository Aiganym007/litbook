import 'package:flutter_test/flutter_test.dart';
import 'package:litbook/features/catalogue/models/author.dart';

void main() {
  test('Author parses nested JSON', () {
    final author = Author.fromJson({
      'author': {'key': '/authors/OL22098A'},
    });

    expect(author.id, 'OL22098A');
  });

  test('Author JSON round trip preserves data', () {
    const author = Author(id: 'OL22098A');
    final restored = Author.fromJson(author.toJson());

    expect(restored.id, author.id);
  });

  test('Author rejects incorrect nested type', () {
    expect(() => Author.fromJson({'author': 42}), throwsA(isA<TypeError>()));
  });
}
