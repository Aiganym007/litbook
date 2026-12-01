import '../../catalogue/models/book.dart';
import 'book_key.dart';
import 'library_item.dart';

class CatalogueLibraryEntry {
  final Book book;
  final LibraryItem? libraryItem;

  const CatalogueLibraryEntry({required this.book, this.libraryItem});

  bool get isInLibrary => libraryItem != null;

  String? get readingStatus => libraryItem?.statusLabel;

  int? get progressPercent => libraryItem?.progressPercent;

  static List<CatalogueLibraryEntry> join(
    List<Book> books,
    List<LibraryItem> libraryItems,
  ) {
    final byKey = <String, LibraryItem>{};

    for (final item in libraryItems) {
      final key = normalizeBookKey(item.bookKey);

      if (key.isNotEmpty) {
        byKey[key] = item;
      }
    }

    return List<CatalogueLibraryEntry>.unmodifiable(
      books.map(
        (book) => CatalogueLibraryEntry(
          book: book,
          libraryItem: byKey[normalizeBookKey(book.id)],
        ),
      ),
    );
  }
}
