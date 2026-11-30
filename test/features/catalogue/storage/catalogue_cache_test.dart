import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:litbook/features/catalogue/models/book.dart';
import 'package:litbook/features/catalogue/storage/catalogue_cache.dart';

void main() {
  late Directory directory;
  late CatalogueCache cache;

  const book = Book(
    id: 'OL138052W',
    title: 'Alice in Wonderland',
    authors: ['Lewis Carroll'],
    coverId: 10527843,
    firstPublishYear: 1865,
  );

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('litbook_test_');

    cache = CatalogueCache(directoryProvider: () async => directory);
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  test('Saves and restores catalogue books', () async {
    await cache.save([book]);

    final restored = await cache.read();

    expect(restored, isNotNull);
    expect(restored?.length, 1);
    expect(restored?.first.toJson(), book.toJson());
  });

  test('Returns null when no cache exists', () async {
    expect(await cache.read(), isNull);
  });

  test('Returns null for corrupted cache', () async {
    final file = File('${directory.path}/catalogue_cache.json');

    await file.writeAsString('invalid json');

    expect(await cache.read(), isNull);
  });

  test('Clears saved catalogue', () async {
    await cache.save([book]);
    await cache.clear();

    expect(await cache.read(), isNull);
  });

  test('Cache survives creation of a new storage instance', () async {
    await cache.save([book]);

    final newCache = CatalogueCache(directoryProvider: () async => directory);

    final restored = await newCache.read();

    expect(restored?.first.title, book.title);
  });
}
