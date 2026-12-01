import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:litbook/core/api/api_client.dart';
import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/core/storage/secure_store.dart';
import 'package:litbook/features/catalogue/models/book.dart';
import 'package:litbook/features/catalogue/repositories/http_catalogue_repository.dart';
import 'package:litbook/features/catalogue/storage/catalogue_cache.dart';

void main() {
  late Directory directory;
  late CatalogueCache cache;

  const book = Book(
    id: 'OL138052W',
    title: 'Alice in Wonderland',
    authors: ['Lewis Carroll'],
  );

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('litbook_repo_');

    cache = CatalogueCache(directoryProvider: () async => directory);
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  HttpCatalogueRepository createRepository(MockClient client) {
    return HttpCatalogueRepository(
      ApiClient(
        client,
        host: 'example.com',
        secureStore: SecureStore(),
        authenticated: false,
      ),
      cache: cache,
    );
  }

  test('Successful API result is saved to cache', () async {
    final repository = createRepository(
      MockClient((request) async {
        return http.Response(
          jsonEncode({
            'docs': [book.toJson()],
          }),
          200,
        );
      }),
    );

    final result = await repository.search(query: 'alice');

    expect(result.isStale, isFalse);
    expect(result.books.first.title, book.title);
    expect((await cache.read())?.first.title, book.title);
  });

  test('Returns cached catalogue when offline', () async {
    await cache.save([book]);

    final repository = createRepository(
      MockClient((request) async {
        throw const SocketException('Offline');
      }),
    );

    final result = await repository.search();

    expect(result.isStale, isTrue);
    expect(result.books.first.title, book.title);
  });

  test('Offline without cache throws NoConnectionException', () async {
    final repository = createRepository(
      MockClient((request) async {
        throw const SocketException('Offline');
      }),
    );

    await expectLater(
      repository.search(),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('Server errors are not hidden by cache', () async {
    await cache.save([book]);

    final repository = createRepository(
      MockClient((request) async {
        return http.Response('{}', 500);
      }),
    );

    await expectLater(repository.search(), throwsA(isA<ServerException>()));
  });

  test('Malformed catalogue title identifies the field', () async {
    final repository = createRepository(
      MockClient((request) async {
        return http.Response(
          jsonEncode({
            'docs': [
              {'key': '/works/OL123W', 'title': 123},
            ],
          }),
          200,
        );
      }),
    );

    await expectLater(
      repository.search(),
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.message,
          'message',
          contains('Catalogue.docs[0].title'),
        ),
      ),
    );
  });

  test('Malformed docs field returns BadResponseException', () async {
    final repository = createRepository(
      MockClient((request) async {
        return http.Response(jsonEncode({'docs': 'invalid'}), 200);
      }),
    );

    await expectLater(
      repository.search(),
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.message,
          'message',
          contains('Catalogue.docs'),
        ),
      ),
    );
  });

  test('Malformed details title identifies the field', () async {
    final repository = createRepository(
      MockClient((request) async {
        return http.Response(
          jsonEncode({'key': '/works/OL123W', 'title': false}),
          200,
        );
      }),
    );

    await expectLater(
      repository.getById('OL123W'),
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.message,
          'message',
          contains('BookDetails.title'),
        ),
      ),
    );
  });
}
