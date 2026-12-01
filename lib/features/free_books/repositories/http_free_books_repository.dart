import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/free_book.dart';
import 'free_books_repository.dart';

class HttpFreeBooksRepository implements FreeBooksRepository {
  final ApiClient _api;

  HttpFreeBooksRepository(this._api);

  @override
  Future<List<FreeBook>> searchBooks({
    String query = '',
    String language = 'en',
  }) async {
    final response = await _api.get(
      '/books/',
      query: {
        'copyright': 'false',
        'mime_type': 'application/epub',
        'languages': language,
        if (query.trim().isNotEmpty) 'search': query.trim(),
      },
    );

    try {
      if (response is! Map<String, dynamic>) {
        throw const FormatException('Expected JSON object');
      }

      final results = response['results'];

      if (results is! List) {
        throw const FormatException('Invalid results field');
      }

      final books = <FreeBook>[];

      for (final item in results) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid book object');
        }

        final book = FreeBook.fromJson(item);

        if (book.canDownload) {
          books.add(book);
        }
      }

      return List.unmodifiable(books);
    } on FormatException catch (error) {
      if (kDebugMode) {
        debugPrint('Invalid Gutendex response: ${error.message}');
      }

      throw const BadResponseException('Invalid free books response.');
    }
  }
}
