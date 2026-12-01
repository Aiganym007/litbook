import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';

import '../models/free_book.dart';
import 'epub_download_repository.dart';

class FakeEpubDownloadRepository implements EpubDownloadRepository {
  void _addFile(Archive archive, String name, String content) {
    final bytes = utf8.encode(content);

    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }

  @override
  Future<File> download(
    FreeBook book, {
    void Function(double? progress)? onProgress,
  }) async {
    onProgress?.call(0);

    final archive = Archive();

    _addFile(archive, 'mimetype', 'application/epub+zip');

    _addFile(archive, 'META-INF/container.xml', '''<?xml version="1.0"?>
<container version="1.0"
 xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
 <rootfiles>
  <rootfile full-path="content.opf"
   media-type="application/oebps-package+xml"/>
 </rootfiles>
</container>''');

    _addFile(archive, 'content.opf', '''<?xml version="1.0"?>
<package xmlns="http://www.idpf.org/2007/opf"
 version="3.0" unique-identifier="book-id">
 <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
  <dc:identifier id="book-id">litbook-demo</dc:identifier>
  <dc:title>LitBook Demo</dc:title>
  <dc:language>en</dc:language>
  <meta property="dcterms:modified">2026-12-02T00:00:00Z</meta>
 </metadata>
 <manifest>
  <item id="chapter1" href="chapter1.xhtml"
   media-type="application/xhtml+xml"/>
  <item id="chapter2" href="chapter2.xhtml"
   media-type="application/xhtml+xml"/>
  <item id="nav" href="nav.xhtml"
   media-type="application/xhtml+xml" properties="nav"/>
 </manifest>
 <spine>
  <itemref idref="chapter1"/>
  <itemref idref="chapter2"/>
 </spine>
</package>''');

    _addFile(archive, 'nav.xhtml', '''<html xmlns="http://www.w3.org/1999/xhtml"
 xmlns:epub="http://www.idpf.org/2007/ops">
 <head><title>Contents</title></head>
 <body><nav epub:type="toc"><ol>
 <li><a href="chapter1.xhtml">Chapter One</a></li>
 <li><a href="chapter2.xhtml">Chapter Two</a></li>
 </ol></nav></body>
</html>''');

    for (var chapter = 1; chapter <= 2; chapter++) {
      final paragraphs = List.generate(
        30,
        (index) =>
            '<p>Demo paragraph ${index + 1}. '
            'Welcome to the LitBook offline reader. '
            'This original sample text demonstrates '
            'pagination, bookmarks and saved reading progress.</p>',
      ).join();

      _addFile(
        archive,
        'chapter$chapter.xhtml',
        '''<html xmlns="http://www.w3.org/1999/xhtml">
<head><title>Chapter $chapter</title></head>
<body><h1>Chapter $chapter</h1>$paragraphs</body>
</html>''',
      );
    }

    onProgress?.call(0.5);

    final bytes = ZipEncoder().encode(archive);

    if (bytes == null) {
      throw const FormatException('Could not create demo EPUB.');
    }

    final directory = await getTemporaryDirectory();

    final file = File('${directory.path}/demo_${book.id}.epub');

    await file.writeAsBytes(bytes);

    onProgress?.call(1);

    return file;
  }
}
