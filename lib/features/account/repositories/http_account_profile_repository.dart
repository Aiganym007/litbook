import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/env.dart';
import '../models/user.dart';
import 'account_profile_repository.dart';

class HttpAccountProfileRepository implements AccountProfileRepository {
  final ApiClient _api;

  HttpAccountProfileRepository(this._api);

  @override
  Future<User> createProfile({
    required String name,
    required String email,
  }) async {
    final response = await _api.post('${Env.apiPrefix}/users', {
      'name': name,
      'email': email,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });

    try {
      final user = User.fromJson(response as Map<String, dynamic>);

      if (user.id.isEmpty || user.name.isEmpty || user.email != email) {
        throw const FormatException('Invalid user profile');
      }

      return user;
    } on TypeError {
      throw _badResponse();
    } on FormatException {
      throw _badResponse();
    }
  }

  BadResponseException _badResponse() {
    if (kDebugMode) {
      log(
        'Invalid Users response: id, name or email',
        name: 'account.repository',
      );
    }

    return const BadResponseException();
  }
}
