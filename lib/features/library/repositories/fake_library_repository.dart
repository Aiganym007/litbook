import '../../../core/api/api_exception.dart';
import '../models/library_item.dart';
import 'library_repository.dart';

class FakeLibraryRepository implements LibraryRepository {
  final List<LibraryItem> _items;
  final Duration delay;

  ApiException? _nextFailure;

  int _nextId = 1;

  FakeLibraryRepository({
    List<LibraryItem>? initialItems,
    this.delay = const Duration(milliseconds: 300),
  }) : _items = List<LibraryItem>.of(initialItems ?? _demoItems());

  static List<LibraryItem> _demoItems() {
    return [
      LibraryItem(
        id: '1',
        bookKey: '/works/OL66554W',
        title: 'Pride and Prejudice',
        author: 'Jane Austen',
        status: 'reading',
        totalPages: 300,
        pagesRead: 120,
        rating: 4,
        notes: 'An enjoyable classic.',
        createdAt: DateTime.utc(2026, 1, 10),
      ),
      LibraryItem(
        id: '2',
        bookKey: '/works/OL45804W',
        title: 'Frankenstein',
        author: 'Mary Shelley',
        status: 'planned',
        totalPages: 280,
        pagesRead: 0,
        notes: '',
        createdAt: DateTime.utc(2026, 1, 11),
      ),
      LibraryItem(
        id: '3',
        bookKey: '/works/OL151573W',
        title: 'The Great Gatsby',
        author: 'F. Scott Fitzgerald',
        status: 'completed',
        totalPages: 180,
        pagesRead: 180,
        rating: 5,
        notes: 'Finished reading.',
        createdAt: DateTime.utc(2026, 1, 12),
      ),
    ];
  }

  void failNext(ApiException exception) {
    _nextFailure = exception;
  }

  Future<void> _prepareRequest() async {
    await Future<void>.delayed(delay);

    final failure = _nextFailure;

    _nextFailure = null;

    if (failure != null) {
      throw failure;
    }
  }

  int _findIndex(String id) {
    final index = _items.indexWhere((item) => item.id == id);

    if (index == -1) {
      throw const NotFoundException();
    }

    return index;
  }

  String _generateId() {
    String id;

    do {
      id = (_nextId++).toString();
    } while (_items.any((item) => item.id == id));

    return id;
  }

  @override
  Future<List<LibraryItem>> getAll() async {
    await _prepareRequest();

    return List<LibraryItem>.unmodifiable(_items);
  }

  @override
  Future<LibraryItem> getById(String id) async {
    await _prepareRequest();

    return _items[_findIndex(id)];
  }

  @override
  Future<LibraryItem> create(LibraryItem item) async {
    await _prepareRequest();

    final createdItem = item.copyWith(id: _generateId());

    _items.add(createdItem);

    return createdItem;
  }

  @override
  Future<LibraryItem> update(LibraryItem item) async {
    await _prepareRequest();

    final index = _findIndex(item.id);

    _items[index] = item;

    return item;
  }

  @override
  Future<void> delete(String id) async {
    await _prepareRequest();

    final index = _findIndex(id);

    _items.removeAt(index);
  }
}
