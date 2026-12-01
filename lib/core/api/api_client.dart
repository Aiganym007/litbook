import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  final http.Client _client;
  final String host;
  final SecureStore _secureStore;
  final bool authenticated;
  final Future<void> Function()? onUnauthorized;

  static const Duration _timeout = Duration(seconds: 10);

  ApiClient(
    this._client, {
    required this.host,
    required this._secureStore,
    this.authenticated = true,
    this.onUnauthorized,
  });

  factory ApiClient.network({
    required String host,
    required SecureStore secureStore,
    bool authenticated = true,
    Future<void> Function()? onUnauthorized,
  }) {
    return ApiClient(
      http.Client(),
      host: host,
      secureStore: secureStore,
      authenticated: authenticated,
      onUnauthorized: onUnauthorized,
    );
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) {
    return _send('GET', path, query: query);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) {
    return _send('POST', path, body: body);
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) {
    return _send('PUT', path, body: body);
  }

  Future<dynamic> delete(String path) {
    return _send('DELETE', path);
  }

  Future<Map<String, String>> _headers() async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authenticated) {
      final token = await _secureStore.readToken();

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.https(host, path, query);
    final stopwatch = Stopwatch()..start();

    int? statusCode;

    try {
      final headers = await _headers();

      final request = http.Request(method, uri);
      request.headers.addAll(headers);

      if (body != null) {
        request.body = jsonEncode(body);
      }

      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);

      statusCode = response.statusCode;

      if (response.statusCode == 401 && authenticated) {
        await onUnauthorized?.call();
      }

      _check(response, method);

      return _decode(response);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      stopwatch.stop();

      if (kDebugMode) {
        log(
          '$method $path ${statusCode ?? 'FAILED'} '
          '${stopwatch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
    }
  }

  void _check(http.Response response, String method) {
    final status = response.statusCode;

    if (status == 401) {
      throw const UnauthorizedException();
    }

    if (status == 404) {
      throw const NotFoundException();
    }

    if (status >= 400 && status < 500) {
      throw ClientException(status);
    }

    if (status >= 500 && status < 600) {
      throw ServerException(status);
    }

    final valid = switch (method) {
      'POST' => status == 201,
      'DELETE' => status == 200 || status == 204,
      _ => status == 200,
    };

    if (!valid) {
      throw BadResponseException('Unexpected HTTP status: $status.');
    }
  }

  dynamic _decode(http.Response response) {
    if (response.statusCode == 204 ||
        (response.bodyBytes.isEmpty && response.statusCode == 200)) {
      return null;
    }

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      if (kDebugMode) {
        log('Invalid JSON response body', name: 'api');
      }
      throw const BadResponseException();
    }
  }
}
