import '../models/book_details.dart';
import '../models/catalogue_result.dart';

abstract interface class CatalogueRepository {
  Future<CatalogueResult> search({String query = '', String searchBy = 'all'});

  Future<BookDetails> getById(String id);
}
