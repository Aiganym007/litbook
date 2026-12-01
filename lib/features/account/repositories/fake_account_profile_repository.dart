import 'dart:convert';

import '../../../core/api/api_exception.dart';
import '../models/user.dart';
import 'account_profile_repository.dart';

class FakeAccountProfileRepository implements AccountProfileRepository {
  ApiException? failure;

  FakeAccountProfileRepository({this.failure});

  @override
  Future<User> createProfile({
    required String name,
    required String email,
  }) async {
    final error = failure;

    if (error != null) {
      throw error;
    }

    return User(
      id: 'fake-${base64Url.encode(utf8.encode(email))}',
      name: name,
      email: email,
    );
  }
}
