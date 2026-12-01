import 'dart:convert';

import '../../../core/env.dart';

abstract final class ReaderAccountScope {
  static String forUser(String userId) {
    final mode = Env.useFakes ? 'fake' : 'real';

    final encoded = base64Url.encode(utf8.encode(userId)).replaceAll('=', '');

    return '${mode}_$encoded';
  }
}
