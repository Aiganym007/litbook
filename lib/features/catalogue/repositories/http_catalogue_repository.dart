import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/book.dart';
import '../models/book_details.dart';
import '../models/catalogue_result.dart';
import 'catalogue_repository.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  final ApiClient _api;

  HttpCatalogueRepository(this._api);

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

    final response = await _api.get('/search.json', query: parameters);

    try {
      final json = response as Map<String, dynamic>;
      final docs = json['docs'] as List<dynamic>;

      final books = docs.asMap().entries.map((entry) {
        try {
          return Book.fromJson(entry.value as Map<String, dynamic>);
        } on TypeError catch (error) {
          throw BadResponseException('Catalogue docs[${entry.key}]: $error');
        } on FormatException catch (error) {
          throw BadResponseException('Catalogue docs[${entry.key}]: $error');
        }
      }).toList();

      return CatalogueResult(books: List<Book>.unmodifiable(books));
    } on TypeError catch (error) {
      throw BadResponseException('Catalogue docs: $error');
    }
  }

  @override
  Future<BookDetails> getById(String id) async {
    final response = await _api.get('/works/$id.json');

    try {
      return BookDetails.fromJson(response as Map<String, dynamic>);
    } on TypeError catch (error) {
      throw BadResponseException('Book details $id: $error');
    } on FormatException catch (error) {
      throw BadResponseException('Book details $id: $error');
    }
  }
}
