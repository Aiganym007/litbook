import '../models/library_item.dart';

abstract interface class LibraryRepository {
  Future<List<LibraryItem>> getAll();

  Future<LibraryItem> getById(String id);

  Future<LibraryItem> create(LibraryItem item);

  Future<LibraryItem> update(LibraryItem item);

  Future<void> delete(String id);
}
