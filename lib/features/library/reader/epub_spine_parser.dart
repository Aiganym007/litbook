import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../models/reader_chapter.dart';
import 'epub_html_parser.dart';

class EpubSpineParser {
  static List<ReaderChapter> parse(List<int> bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);

    final files = {
      for (final file in archive.files)
        if (file.isFile) file.name: file,
    };

    final container = files['META-INF/container.xml'];

    if (container == null) return [];

    final containerXml = XmlDocument.parse(utf8.decode(container.content));

    final rootfiles = containerXml.descendantElements.where(
      (element) => element.name.local == 'rootfile',
    );

    if (rootfiles.isEmpty) return [];

    final packagePath = rootfiles.first.getAttribute('full-path');

    if (packagePath == null) return [];

    final packageFile = files[packagePath];

    if (packageFile == null) return [];

    final packageXml = XmlDocument.parse(utf8.decode(packageFile.content));

    final manifest = <String, String>{};

    final manifestItems = packageXml.descendantElements.where(
      (element) =>
          element.name.local == 'item' &&
          element.parentElement?.name.local == 'manifest',
    );

    for (final item in manifestItems) {
      final id = item.getAttribute('id');
      final href = item.getAttribute('href');
      final mediaType = item.getAttribute('media-type');

      if (id == null || href == null) continue;

      if (mediaType != 'application/xhtml+xml' && mediaType != 'text/html') {
        continue;
      }

      manifest[id] = href;
    }

    final result = <ReaderChapter>[];

    final spineItems = packageXml.descendantElements.where(
      (element) =>
          element.name.local == 'itemref' &&
          element.parentElement?.name.local == 'spine',
    );

    for (final item in spineItems) {
      if (item.getAttribute('linear') == 'no') continue;

      final id = item.getAttribute('idref');

      if (id == null) continue;

      final href = manifest[id];

      if (href == null) continue;

      final resolved = Uri(path: packagePath).resolve(href);

      if (resolved.hasScheme || resolved.hasAuthority) continue;

      final file = files[resolved.path];

      if (file == null) continue;

      final chapter = _parseChapter(
        utf8.decode(file.content, allowMalformed: true),
        result.length + 1,
      );

      if (chapter != null) {
        result.add(chapter);
      }
    }

    return List<ReaderChapter>.unmodifiable(result);
  }

  static ReaderChapter? _parseChapter(String content, int number) {
    final document = EpubHtmlParser.parse(content);

    for (final element in document.querySelectorAll('script, style, head')) {
      element.remove();
    }

    final body = document.body;

    if (body == null) return null;

    final paragraphs = body.querySelectorAll('p, h1, h2, h3, blockquote, li');

    final text = paragraphs.isEmpty
        ? body.text.trim()
        : paragraphs
              .map((element) => element.text.trim())
              .where((value) => value.isNotEmpty)
              .join('\n\n');

    if (text.isEmpty) return null;

    final heading = body.querySelector('h1, h2, h3')?.text.trim();

    return ReaderChapter(
      title: heading == null || heading.isEmpty ? 'Chapter $number' : heading,
      text: text,
    );
  }
}
