import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/features/library/reader/epub_html_parser.dart';

void main() {
  test('Preserves body after a self-closing XHTML title', () {
    final document = EpubHtmlParser.parse('''
      <html xmlns="http://www.w3.org/1999/xhtml">
        <head><title/></head>
        <body><p>Chapter text</p></body>
      </html>
    ''');

    expect(document.body?.text.trim(), 'Chapter text');
  });

  test('Supports spaces in self-closing title tags', () {
    final document = EpubHtmlParser.parse('''
      <html>
        <head><title /></head>
        <body><p>Readable text</p></body>
      </html>
    ''');

    expect(document.body?.text.trim(), 'Readable text');
  });

  test('Supports uppercase XHTML title tags', () {
    final document = EpubHtmlParser.parse('''
      <html>
        <head><TITLE/></head>
        <body><p>Chapter one</p></body>
      </html>
    ''');

    expect(document.body?.text.trim(), 'Chapter one');
  });

  test('Preserves normal HTML title and body', () {
    final document = EpubHtmlParser.parse('''
      <html>
        <head><title>My Book</title></head>
        <body><p>Hello reader</p></body>
      </html>
    ''');

    expect(document.querySelector('title')?.text, 'My Book');

    expect(document.body?.text.trim(), 'Hello reader');
  });

  test('Preserves Cyrillic book text', () {
    final document = EpubHtmlParser.parse('''
      <html>
        <head><title/></head>
        <body><p>Первая глава книги</p></body>
      </html>
    ''');

    expect(document.body?.text.trim(), 'Первая глава книги');
  });
}
