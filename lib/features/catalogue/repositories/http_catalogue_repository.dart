import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/book.dart';
import '../models/book_details.dart';
import '../models/catalogue_result.dart';
import '../storage/catalogue_cache.dart';
import 'catalogue_repository.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  final ApiClient _api;
  final CatalogueCache _cache;

  HttpCatalogueRepository(this._api, {CatalogueCache? cache})
    : _cache = cache ?? CatalogueCache();

  @override
  Future<CatalogueResult> search({
    String query = '',
    String searchBy = 'all',
  }) async {
    final parameter = switch (searchBy) {
      'title' => 'title',
      'author' => 'author',
      _ => 'q',
    };

    final parameters = <String, String>{
      'limit': '30',
      'fields': 'key,title,author_name,cover_i,first_publish_year',
    };

    if (query.trim().isEmpty) {
      parameters['q'] = 'subject:fiction';
    } else {
      parameters[parameter] = query.trim();
    }

    try {
      final response = await _api.get('/search.json', query: parameters);

      final books = _parseBooks(response);

      await _cache.save(books);

      return CatalogueResult(books: books);
    } on NoConnectionException {
      final cachedBooks = await _cache.read();

      if (cachedBooks == null) {
        rethrow;
      }

      return CatalogueResult(books: cachedBooks, isStale: true);
    }
  }

  BadResponseException _badResponse(String field) {
    if (kDebugMode) {
      log('Invalid response field: $field', name: 'catalogue.repository');
    }

    return BadResponseException('Invalid response field: $field');
  }

  void _validateBookFields(Map<String, dynamic> json, String path) {
    if (json['key'] is! String) {
      throw _badResponse('$path.key');
    }

    if (json['title'] is! String) {
      throw _badResponse('$path.title');
    }

    final authors = json['author_name'];

    if (authors != null &&
        (authors is! List || authors.any((item) => item is! String))) {
      throw _badResponse('$path.author_name');
    }

    for (final field in ['cover_i', 'first_publish_year']) {
      final value = json[field];

      if (value != null && value is! num) {
        throw _badResponse('$path.$field');
      }
    }
  }

  List<Book> _parseBooks(dynamic response) {
    try {
      final json = response as Map<String, dynamic>;
      final rawDocs = json['docs'];

      if (rawDocs is! List) {
        throw _badResponse('Catalogue.docs');
      }

      final docs = rawDocs;

      return List<Book>.unmodifiable(
        docs.asMap().entries.map((entry) {
          try {
            final path = 'Catalogue.docs[${entry.key}]';
            final item = entry.value;

            if (item is! Map<String, dynamic>) {
              throw _badResponse(path);
            }

            _validateBookFields(item, path);

            return Book.fromJson(item);
          } on TypeError {
            throw _badResponse('Catalogue.docs[${entry.key}]');
          } on FormatException {
            throw _badResponse('Catalogue.docs[${entry.key}]');
          }
        }),
      );
    } on TypeError {
      throw _badResponse('Catalogue.docs');
    }
  }

  @override
  Future<BookDetails> getById(String id) async {
    final response = await _api.get('/works/$id.json');

    try {
      final json = response as Map<String, dynamic>;

      if (json['title'] is! String) {
        throw _badResponse('BookDetails.title');
      }

      if (json['key'] is! String) {
        throw _badResponse('BookDetails.key');
      }

      final description = json['description'];

      if (description != null &&
          description is! String &&
          description is! Map<String, dynamic>) {
        throw _badResponse('BookDetails.description');
      }

      if (description is Map<String, dynamic> &&
          description['value'] != null &&
          description['value'] is! String) {
        throw _badResponse('BookDetails.description.value');
      }

      return BookDetails.fromJson(json);
    } on TypeError {
      throw _badResponse('BookDetails');
    } on FormatException {
      throw _badResponse('BookDetails');
    }
  }
}
