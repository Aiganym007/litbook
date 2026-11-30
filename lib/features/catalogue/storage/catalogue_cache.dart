import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/book.dart';

class CatalogueCache {
  final Future<Directory> Function() _directoryProvider;

  CatalogueCache({Future<Directory> Function()? directoryProvider})
    : _directoryProvider =
          directoryProvider ?? getApplicationDocumentsDirectory;

  Future<File> _getFile() async {
    final directory = await _directoryProvider();

    return File('${directory.path}/catalogue_cache.json');
  }

  Future<void> save(List<Book> books) async {
    try {
      final file = await _getFile();

      final data = {
        'savedAt': DateTime.now().toIso8601String(),
        'books': books.map((book) => book.toJson()).toList(),
      };

      await file.writeAsString(jsonEncode(data), flush: true);
    } on FileSystemException catch (error) {
      if (kDebugMode) {
        debugPrint('Catalogue cache write failed: $error');
      }
    }
  }

  Future<List<Book>?> read() async {
    try {
      final file = await _getFile();

      if (!await file.exists()) {
        return null;
      }

      final content = await file.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;
      final books = json['books'] as List<dynamic>;

      return List<Book>.unmodifiable(
        books.map((item) => Book.fromJson(item as Map<String, dynamic>)),
      );
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> clear() async {
    final file = await _getFile();

    if (await file.exists()) {
      await file.delete();
    }
  }
}
