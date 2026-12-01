import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/api/api_exception.dart';
import '../models/free_book.dart';
import 'free_books_repository.dart';

List<FreeBook> parseGutenbergCatalogue(String source) {
  final data = jsonDecode(source);

  if (data is! List) {
    throw const FormatException('Invalid catalogue.');
  }

  return List<FreeBook>.unmodifiable(
    data.map((item) {
      final row = item as Map<String, dynamic>;
      final id = row['id'] as int;

      return FreeBook(
        id: id,
        title: row['title'] as String,
        authors: List<String>.unmodifiable(row['authors'] as List),
        languages: List<String>.unmodifiable(row['languages'] as List),
        copyright: null,
        downloadCount: 0,
        epubUrl: 'https://gutenberg.pglaf.org/cache/epub/$id/pg$id.epub',
        coverUrl:
            'https://gutenberg.pglaf.org/cache/epub/$id/pg$id.cover.medium.jpg',
      );
    }),
  );
}

class LocalFreeBooksRepository implements FreeBooksRepository {
  static const _asset = 'assets/catalogue/gutenberg_catalogue.json';

  static Future<List<FreeBook>>? _catalogue;

  static const _pageSize = 60;

  Future<List<FreeBook>> _loadCatalogue() async {
    try {
      return await (_catalogue ??= _readCatalogue());
    } catch (error) {
      _catalogue = null;

      if (kDebugMode) {
        debugPrint('Gutenberg catalogue error: ${error.runtimeType}');
      }

      throw const BadResponseException(
        'Could not load the local book catalogue.',
      );
    }
  }

  Future<List<FreeBook>> _readCatalogue() async {
    final source = await rootBundle.loadString(_asset);

    return compute(parseGutenbergCatalogue, source);
  }

  @override
  Future<List<FreeBook>> searchBooks({
    String query = '',
    String language = 'en',
  }) async {
    final books = await _loadCatalogue();

    final words = query
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    final matches = books.where((book) {
      final matchesLanguage =
          language.isEmpty || book.languages.contains(language);

      if (!matchesLanguage) return false;

      final searchable = '${book.title} ${book.authorLabel}'.toLowerCase();

      return words.every(searchable.contains);
    });

    return List.unmodifiable(matches.take(_pageSize));
  }
}
