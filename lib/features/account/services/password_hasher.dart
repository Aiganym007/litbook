import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class PasswordHasher {
  final Pbkdf2 _algorithm = Pbkdf2.hmacSha256(iterations: 600000, bits: 256);

  String generateSalt() {
    final random = Random.secure();

    final bytes = List<int>.generate(16, (_) => random.nextInt(256));

    return base64Encode(bytes);
  }

  Future<String> hash(String password, String salt) async {
    final key = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: base64Decode(salt),
    );

    final bytes = await key.extractBytes();

    return base64Encode(bytes);
  }

  Future<bool> verify({
    required String password,
    required String salt,
    required String expectedHash,
  }) async {
    final actualHash = await hash(password, salt);

    final actual = base64Decode(actualHash);
    final expected = base64Decode(expectedHash);

    if (actual.length != expected.length) {
      return false;
    }

    var difference = 0;

    for (var i = 0; i < actual.length; i++) {
      difference |= actual[i] ^ expected[i];
    }

    return difference == 0;
  }
}
