import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:litbook/core/api/api_client.dart';
import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/core/storage/secure_store.dart';
import 'package:litbook/features/library/models/library_item.dart';
import 'package:litbook/features/library/repositories/http_library_repository.dart';

void main() {
  final book = LibraryItem(
    id: '1',
    bookKey: '/works/OL82563W',
    title: 'Harry Potter',
    author: 'J. K. Rowling',
    status: 'reading',
    totalPages: 300,
    pagesRead: 100,
    notes: '',
    createdAt: DateTime.utc(2026, 1, 1),
  );

  Map<String, dynamic> ownedBook(String id, String userId) {
    return {...book.toJson(), 'id': id, 'userId': userId};
  }

  HttpLibraryRepository createRepository(
    Future<http.Response> Function(http.Request) handler, {
    String userId = 'alice',
  }) {
    final client = MockClient(handler);

    addTearDown(client.close);

    final api = ApiClient(
      client,
      host: 'example.com',
      secureStore: SecureStore(),
      authenticated: false,
    );

    return HttpLibraryRepository(api, userId: userId);
  }

  test('Library only returns current user books', () async {
    final repository = createRepository((request) async {
      return http.Response(
        jsonEncode([
          ownedBook('1', 'alice'),
          ownedBook('2', 'emma'),
          ownedBook('3', 'demo-reader'),
        ]),
        200,
      );
    });

    final items = await repository.getAll();

    expect(items, hasLength(1));
    expect(items.single.id, '1');
  });

  test('New user receives an empty library', () async {
    final repository = createRepository((request) async {
      return http.Response(
        jsonEncode([ownedBook('1', 'alice'), ownedBook('2', 'emma')]),
        200,
      );
    }, userId: 'new-reader');

    expect(await repository.getAll(), isEmpty);
  });

  test('Created book contains current user ID', () async {
    final repository = createRepository((request) async {
      expect(request.method, 'POST');

      final body = jsonDecode(request.body) as Map<String, dynamic>;

      expect(body['userId'], 'alice');
      expect(body.containsKey('id'), isFalse);

      return http.Response(jsonEncode({...body, 'id': '10'}), 201);
    });

    final saved = await repository.create(book);

    expect(saved.id, '10');
    expect(saved.title, book.title);
  });

  test('Another user book cannot be opened', () async {
    final repository = createRepository((request) async {
      return http.Response(jsonEncode(ownedBook('2', 'emma')), 200);
    });

    await expectLater(
      repository.getById('2'),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('Another user book cannot be updated', () async {
    final methods = <String>[];

    final repository = createRepository((request) async {
      methods.add(request.method);

      return http.Response(jsonEncode(ownedBook('1', 'emma')), 200);
    });

    await expectLater(
      repository.update(book),
      throwsA(isA<NotFoundException>()),
    );

    expect(methods, ['GET']);
  });

  test('Another user book cannot be deleted', () async {
    final methods = <String>[];

    final repository = createRepository((request) async {
      methods.add(request.method);

      return http.Response(jsonEncode(ownedBook('2', 'emma')), 200);
    });

    await expectLater(
      repository.delete('2'),
      throwsA(isA<NotFoundException>()),
    );

    expect(methods, ['GET']);
  });

  test('Invalid owned library record produces BadResponse', () async {
    final repository = createRepository((request) async {
      return http.Response(
        jsonEncode([
          {...ownedBook('1', 'alice'), 'pagesRead': 'invalid'},
        ]),
        200,
      );
    });

    await expectLater(
      repository.getAll(),
      throwsA(isA<BadResponseException>()),
    );
  });
}
