import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/features/library/reader/epub_spine_parser.dart';

List<int> createEpub({
  bool includeContainer = true,
  bool reverseSpine = false,
  bool includeNonLinear = false,
}) {
  final archive = Archive();

  void addFile(String name, String content) {
    final bytes = utf8.encode(content);

    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }

  if (includeContainer) {
    addFile('META-INF/container.xml', '''
      <container xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
        <rootfiles>
          <rootfile full-path="OEBPS/content.opf"
            media-type="application/oebps-package+xml"/>
        </rootfiles>
      </container>
      ''');
  }

  final spine = reverseSpine
      ? '<itemref idref="two"/><itemref idref="one"/>'
      : '<itemref idref="one"/><itemref idref="two"/>';

  final extra = includeNonLinear ? '<itemref idref="extra" linear="no"/>' : '';

  addFile('OEBPS/content.opf', '''
    <package xmlns="http://www.idpf.org/2007/opf">
      <manifest>
        <item id="one" href="text/chapter1.xhtml"
          media-type="application/xhtml+xml"/>
        <item id="two" href="text/chapter2.xhtml"
          media-type="application/xhtml+xml"/>
        <item id="extra" href="text/extra.xhtml"
          media-type="application/xhtml+xml"/>
      </manifest>
      <spine>
        $spine
        $extra
      </spine>
    </package>
    ''');

  addFile(
    'OEBPS/text/chapter2.xhtml',
    '<html><head><title/></head>'
        '<body><h1>Chapter Two</h1>'
        '<p>Second chapter text.</p></body></html>',
  );

  addFile(
    'OEBPS/text/chapter1.xhtml',
    '<html><head><title/></head>'
        '<body><h1>Chapter One</h1>'
        '<p>First chapter text.</p></body></html>',
  );

  addFile(
    'OEBPS/text/extra.xhtml',
    '<html><body><h1>Extra</h1>'
        '<p>Additional content.</p></body></html>',
  );

  final bytes = ZipEncoder().encode(archive);

  if (bytes == null) {
    throw StateError('Could not create test EPUB.');
  }

  return bytes;
}

void main() {
  test('Reads chapters in spine order instead of ZIP order', () {
    final chapters = EpubSpineParser.parse(createEpub());

    expect(chapters.length, 2);

    expect(chapters.map((chapter) => chapter.title).toList(), [
      'Chapter One',
      'Chapter Two',
    ]);
  });

  test('Respects reversed spine order', () {
    final chapters = EpubSpineParser.parse(createEpub(reverseSpine: true));

    expect(chapters.map((chapter) => chapter.title).toList(), [
      'Chapter Two',
      'Chapter One',
    ]);
  });

  test('Extracts readable XHTML text', () {
    final chapters = EpubSpineParser.parse(createEpub());

    expect(chapters.first.text, contains('First chapter text.'));
    expect(chapters.last.text, contains('Second chapter text.'));
  });

  test('Skips non-linear content in the reading sequence', () {
    final chapters = EpubSpineParser.parse(createEpub(includeNonLinear: true));

    expect(chapters.length, 2);

    expect(chapters.any((chapter) => chapter.title == 'Extra'), isFalse);
  });

  test('Missing container returns empty result for fallback', () {
    final chapters = EpubSpineParser.parse(createEpub(includeContainer: false));

    expect(chapters, isEmpty);
  });
}
