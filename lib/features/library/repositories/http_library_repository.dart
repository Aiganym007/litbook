import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/env.dart';
import '../models/library_item.dart';
import 'library_repository.dart';

class HttpLibraryRepository implements LibraryRepository {
  final ApiClient _apiClient;
  final String userId;

  HttpLibraryRepository(this._apiClient, {this.userId = 'demo-reader'});

  static const String _path = '${Env.apiPrefix}/library';

  BadResponseException _badResponse(String field) {
    if (kDebugMode) {
      log('Invalid response: $field', name: 'library.repository');
    }

    return BadResponseException(field);
  }

  LibraryItem _parseItem(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw _badResponse('Library: expected a JSON object.');
    }

    try {
      return LibraryItem.fromJson(data);
    } on FormatException catch (error) {
      throw _badResponse('Library: ${error.message}');
    } on TypeError {
      throw _badResponse('Library: invalid field type.');
    }
  }

  bool _belongsToUser(dynamic data) {
    return data is Map<String, dynamic> && data['userId'] == userId;
  }

  LibraryItem _parseOwnedItem(dynamic data) {
    if (!_belongsToUser(data)) {
      throw const NotFoundException();
    }

    return _parseItem(data);
  }

  String _itemPath(String id) {
    return '$_path/${Uri.encodeComponent(id)}';
  }

  Map<String, dynamic> _requestBody(LibraryItem item) {
    final body = item.toJson();

    body.remove('id');
    body['userId'] = userId;

    return body;
  }

  @override
  Future<List<LibraryItem>> getAll() async {
    final data = await _apiClient.get(_path);

    if (data is! List) {
      throw _badResponse('Library: expected a JSON array.');
    }

    return List<LibraryItem>.unmodifiable(
      data.where(_belongsToUser).map(_parseItem),
    );
  }

  @override
  Future<LibraryItem> getById(String id) async {
    final data = await _apiClient.get(_itemPath(id));

    return _parseOwnedItem(data);
  }

  @override
  Future<LibraryItem> create(LibraryItem item) async {
    final data = await _apiClient.post(_path, _requestBody(item));

    return _parseOwnedItem(data);
  }

  @override
  Future<LibraryItem> update(LibraryItem item) async {
    await getById(item.id);

    final data = await _apiClient.put(_itemPath(item.id), _requestBody(item));

    return _parseOwnedItem(data);
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    await _apiClient.delete(_itemPath(id));
  }
}
