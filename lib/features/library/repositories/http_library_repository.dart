import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/env.dart';
import '../models/library_item.dart';
import 'library_repository.dart';

class HttpLibraryRepository implements LibraryRepository {
  final ApiClient _apiClient;

  HttpLibraryRepository(this._apiClient);

  static const String _path = '${Env.apiPrefix}/library';

  LibraryItem _parseItem(dynamic data) {
    if (data is! Map<String, dynamic>) {
      throw const BadResponseException('Library: expected a JSON object.');
    }

    try {
      return LibraryItem.fromJson(data);
    } on FormatException catch (error) {
      throw BadResponseException('Library: ${error.message}');
    } on TypeError {
      throw const BadResponseException('Library: invalid field type.');
    }
  }

  String _itemPath(String id) {
    return '$_path/${Uri.encodeComponent(id)}';
  }

  Map<String, dynamic> _requestBody(LibraryItem item) {
    final body = item.toJson();

    body.remove('id');

    return body;
  }

  @override
  Future<List<LibraryItem>> getAll() async {
    final data = await _apiClient.get(_path);

    if (data is! List) {
      throw const BadResponseException('Library: expected a JSON array.');
    }

    return data.map(_parseItem).toList(growable: false);
  }

  @override
  Future<LibraryItem> getById(String id) async {
    final data = await _apiClient.get(_itemPath(id));

    return _parseItem(data);
  }

  @override
  Future<LibraryItem> create(LibraryItem item) async {
    final data = await _apiClient.post(_path, _requestBody(item));

    return _parseItem(data);
  }

  @override
  Future<LibraryItem> update(LibraryItem item) async {
    final data = await _apiClient.put(_itemPath(item.id), _requestBody(item));

    return _parseItem(data);
  }

  @override
  Future<void> delete(String id) async {
    await _apiClient.delete(_itemPath(id));
  }
}
