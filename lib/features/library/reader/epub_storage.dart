import 'dart:isolate';
import 'dart:convert';
import 'dart:io';
import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'package:epubx/epubx.dart';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:html/parser.dart' as html;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/local_epub_book.dart';
import '../models/reader_chapter.dart';
import 'epub_html_parser.dart';
import 'epub_spine_parser.dart';

class EpubStorage {
  final String accountScope;

  EpubStorage({this.accountScope = 'unassigned'});

  String get _storageKey => 'local_epub_books_$accountScope';

  Future<Directory> _directory() async {
    final documents = await getApplicationDocumentsDirectory();

    return Directory(
      '${documents.path}/reader_accounts/$accountScope/epub_books',
    ).create(recursive: true);
  }

  Future<LocalEpubBook?> importEpub() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['epub'],
    );

    if (files.isEmpty) return null;

    final picked = files.first;
    final directory = await _directory();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final fileName = '$id.epub';
    final destination = File('${directory.path}/$fileName');

    try {
      await picked.readAsByteStream().cast<List<int>>().pipe(
        destination.openWrite(),
      );

      final parsePath = destination.path;

      final parsed = await Isolate.run(() async {
        final bytes = await File(parsePath).readAsBytes();
        final epub = await _readEpub(bytes);
        final chapters = _readOrderedChapters(bytes, epub);

        return (title: epub?.Title?.trim(), chapters: chapters);
      });

      final chapters = parsed.chapters;

      if (chapters.isEmpty) {
        throw const FormatException('No readable chapters.');
      }

      final title = parsed.title;

      return LocalEpubBook(
        id: id,
        title: title == null || title.isEmpty
            ? picked.name.replaceFirst(
                RegExp(r'\.epub$', caseSensitive: false),
                '',
              )
            : title,
        fileName: fileName,
        totalChapters: chapters.length,
      );
    } on Exception {
      if (await destination.exists()) {
        await destination.delete();
      }
      rethrow;
    }
  }

  Future<LocalEpubBook> importDownloadedEpub({
    required File source,
    required int gutenbergId,
    required String title,
  }) async {
    if (gutenbergId <= 0) {
      throw const FormatException('Invalid Gutenberg ID.');
    }

    final directory = await _directory();
    final id = 'gutenberg_$gutenbergId';
    final fileName = '$id.epub';
    final destination = File('${directory.path}/$fileName');

    final bytes = await source.readAsBytes();
    final epub = await _readEpub(bytes);
    final chapters = _readOrderedChapters(bytes, epub);

    if (chapters.isEmpty) {
      throw const FormatException('No readable chapters.');
    }

    try {
      await source.copy(destination.path);

      return LocalEpubBook(
        id: id,
        title: title,
        fileName: fileName,
        totalChapters: chapters.length,
      );
    } on Exception {
      if (await destination.exists()) {
        await destination.delete();
      }

      rethrow;
    }
  }

  static Future<EpubBook?> _readEpub(List<int> bytes) async {
    try {
      return await EpubReader.readBook(bytes);
    } on RangeError catch (error) {
      if (kDebugMode) {
        log('EPUB navigation reader failed: $error', name: 'epub.storage');
      }

      return null;
    } on Exception catch (error) {
      if (kDebugMode) {
        log(
          'EPUB metadata reader failed: ${error.runtimeType}',
          name: 'epub.storage',
        );
      }

      return null;
    }
  }

  static List<ReaderChapter> _readOrderedChapters(
    List<int> bytes,
    EpubBook? book,
  ) {
    try {
      final ordered = EpubSpineParser.parse(bytes);

      if (ordered.isNotEmpty) return ordered;
    } on Exception catch (error) {
      if (kDebugMode) {
        log(
          'EPUB spine parser failed: ${error.runtimeType}',
          name: 'epub.storage',
        );
      }
    }

    if (book != null) {
      final chapters = _extractChapters(book);

      if (chapters.isNotEmpty) return chapters;
    }

    return _extractFromArchive(bytes);
  }

  static List<ReaderChapter> _extractChapters(EpubBook book) {
    final result = <ReaderChapter>[];
    final seen = <String>{};

    void addChapter(String? title, String? content) {
      if (content == null || content.trim().isEmpty) return;

      final document = EpubHtmlParser.parse(content);

      for (final element in document.querySelectorAll('script, style, head')) {
        element.remove();
      }

      final body = document.body;

      if (body == null) return;

      for (final element in body.querySelectorAll(
        'p, div, h1, h2, h3, li, blockquote, br',
      )) {
        element.append(html.parseFragment('\n\n'));
      }

      final text = body.text.trim();

      if (text.isEmpty || !seen.add(text)) return;

      final heading = document.querySelector('h1, h2, h3')?.text.trim();

      final chapterTitle = heading != null && heading.isNotEmpty
          ? heading
          : title != null && title.trim().isNotEmpty
          ? title
          : 'Chapter ${result.length + 1}';

      result.add(ReaderChapter(title: chapterTitle, text: text));
    }

    void visit(List<EpubChapter> chapters) {
      for (final chapter in chapters) {
        addChapter(chapter.Title, chapter.HtmlContent);
        visit(chapter.SubChapters ?? []);
      }
    }

    visit(book.Chapters ?? []);

    if (result.isEmpty) {
      final files = book.Content?.Html ?? {};

      for (final entry in files.entries) {
        addChapter(null, entry.value.Content);
      }
    }

    return List<ReaderChapter>.unmodifiable(result);
  }

  static List<ReaderChapter> _extractFromArchive(List<int> bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final result = <ReaderChapter>[];
    final seen = <String>{};

    for (final file in archive.files) {
      if (!file.isFile) continue;

      final name = file.name.toLowerCase();

      if (!name.endsWith('.html') &&
          !name.endsWith('.xhtml') &&
          !name.endsWith('.htm')) {
        continue;
      }

      if (name.endsWith('nav.xhtml') ||
          name.endsWith('toc.xhtml') ||
          name.endsWith('cover.xhtml')) {
        continue;
      }

      final content = utf8.decode(file.content, allowMalformed: true);

      final document = EpubHtmlParser.parse(content);

      for (final element in document.querySelectorAll('script, style, head')) {
        element.remove();
      }

      final body = document.body;

      if (body == null) continue;

      final paragraphs = body.querySelectorAll('p, h1, h2, h3, blockquote, li');

      final text = paragraphs.isEmpty
          ? body.text.trim()
          : paragraphs
                .map((element) => element.text.trim())
                .where((value) => value.isNotEmpty)
                .join('\n\n');

      if (text.isEmpty || !seen.add(text)) continue;

      final heading = body.querySelector('h1, h2, h3')?.text.trim();

      result.add(
        ReaderChapter(
          title: heading == null || heading.isEmpty
              ? 'Chapter ${result.length + 1}'
              : heading,
          text: text,
        ),
      );
    }

    return List<ReaderChapter>.unmodifiable(result);
  }

  static Future<List<ReaderChapter>> _parseFile(String path) async {
    final bytes = await File(path).readAsBytes();

    try {
      final ordered = EpubSpineParser.parse(bytes);

      if (ordered.isNotEmpty) {
        return ordered;
      }
    } on Exception catch (error) {
      if (kDebugMode) {
        log(
          'EPUB spine parser failed: ${error.runtimeType}',
          name: 'epub.storage',
        );
      }
    }

    final epub = await _readEpub(bytes);

    if (epub != null) {
      final chapters = _extractChapters(epub);

      if (chapters.isNotEmpty) {
        return chapters;
      }
    }

    return _extractFromArchive(bytes);
  }

  Future<List<ReaderChapter>> readChapters(LocalEpubBook book) async {
    final directory = await _directory();
    final path = '${directory.path}/${book.fileName}';

    return Isolate.run(() => _parseFile(path));
  }

  Future<List<LocalEpubBook>> loadBooks() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_storageKey);

    if (value == null) return [];

    return (jsonDecode(value) as List<dynamic>)
        .map((item) => LocalEpubBook.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveBooks(List<LocalEpubBook> books) async {
    final preferences = await SharedPreferences.getInstance();

    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(books.map((book) => book.toJson()).toList()),
    );

    if (!saved) {
      throw const FileSystemException('Could not save EPUB data.');
    }
  }

  Future<void> deleteBook(LocalEpubBook book) async {
    final directory = await _directory();
    final file = File('${directory.path}/${book.fileName}');

    if (await file.exists()) {
      await file.delete();
    }
  }
}
