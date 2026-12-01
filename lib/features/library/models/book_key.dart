String normalizeBookKey(String value) {
  final key = value.trim();

  if (key.isEmpty) {
    return '';
  }

  if (key.startsWith('/works/')) {
    return key;
  }

  return '/works/$key';
}

bool sameBookKey(String first, String second) {
  final firstKey = normalizeBookKey(first);
  final secondKey = normalizeBookKey(second);

  return firstKey.isNotEmpty && secondKey.isNotEmpty && firstKey == secondKey;
}
