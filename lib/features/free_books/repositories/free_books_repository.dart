import '../models/free_book.dart';

abstract interface class FreeBooksRepository {
  Future<List<FreeBook>> searchBooks({
    String query = '',
    String language = 'en',
  });
}
