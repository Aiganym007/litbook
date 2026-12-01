import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:litbook/core/api/api_client.dart';
import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/core/storage/secure_store.dart';

void main() {
  ApiClient createClient(MockClient client) {
    return ApiClient(
      client,
      host: 'example.com',
      secureStore: SecureStore(),
      authenticated: false,
    );
  }

  test('GET returns decoded JSON', () async {
    final api = createClient(
      MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.scheme, 'https');
        return http.Response('{"title":"Alice"}', 200);
      }),
    );

    final result = await api.get('/books');

    expect(result['title'], 'Alice');
  });

  test('404 maps to NotFoundException', () async {
    final api = createClient(
      MockClient((request) async {
        return http.Response('{}', 404);
      }),
    );

    await expectLater(api.get('/books/999'), throwsA(isA<NotFoundException>()));
  });

  test('500 maps to ServerException', () async {
    final api = createClient(
      MockClient((request) async {
        return http.Response('{}', 500);
      }),
    );

    await expectLater(api.get('/books'), throwsA(isA<ServerException>()));
  });

  test('401 maps to UnauthorizedException', () async {
    final api = createClient(
      MockClient((request) async {
        return http.Response('{}', 401);
      }),
    );

    await expectLater(api.get('/books'), throwsA(isA<UnauthorizedException>()));
  });

  test('SocketException maps to NoConnectionException', () async {
    final api = createClient(
      MockClient((request) async {
        throw const SocketException('Offline');
      }),
    );

    await expectLater(api.get('/books'), throwsA(isA<NoConnectionException>()));
  });

  test('Invalid JSON maps to BadResponseException', () async {
    final api = createClient(
      MockClient((request) async {
        return http.Response('invalid json', 200);
      }),
    );

    await expectLater(api.get('/books'), throwsA(isA<BadResponseException>()));
  });

  test('POST sends JSON and accepts status 201', () async {
    final api = createClient(
      MockClient((request) async {
        expect(request.method, 'POST');
        expect(jsonDecode(request.body)['title'], 'Alice');
        return http.Response('{"id":"1","title":"Alice"}', 201);
      }),
    );

    final result = await api.post('/books', {'title': 'Alice'});

    expect(result['id'], '1');
  });

  test('DELETE accepts status 204', () async {
    final api = createClient(
      MockClient((request) async {
        expect(request.method, 'DELETE');
        return http.Response('', 204);
      }),
    );

    final result = await api.delete('/books/1');

    expect(result, isNull);
  });

  test('Authenticated 401 invokes session expiration callback', () async {
    var expired = false;

    final api = ApiClient(
      MockClient((request) async => http.Response('{}', 401)),
      host: 'example.com',
      secureStore: _TestSecureStore(),
      authenticated: true,
      onUnauthorized: () async {
        expired = true;
      },
    );

    await expectLater(
      api.get('/library'),
      throwsA(isA<UnauthorizedException>()),
    );

    expect(expired, isTrue);
  });

  test('Public API 401 does not expire user session', () async {
    var expired = false;

    final api = ApiClient(
      MockClient((request) async => http.Response('{}', 401)),
      host: 'example.com',
      secureStore: _TestSecureStore(),
      authenticated: false,
      onUnauthorized: () async {
        expired = true;
      },
    );

    await expectLater(api.get('/books'), throwsA(isA<UnauthorizedException>()));

    expect(expired, isFalse);
  });
}

class _TestSecureStore extends SecureStore {
  @override
  Future<String?> readToken() async => 'test-token';
}
