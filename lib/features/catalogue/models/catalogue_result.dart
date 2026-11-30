import 'book.dart';

class CatalogueResult {
  final List<Book> books;
  final bool isStale;

  const CatalogueResult({required this.books, this.isStale = false});
}
