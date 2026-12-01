abstract final class Env {
  static const String name = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  static const String catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'openlibrary.org',
  );

  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: '6b0dc0fe895470b8a160d5f9.mockapi.io',
  );

  static const String apiPrefix = String.fromEnvironment(
    'API_PREFIX',
    defaultValue: '/api/v1',
  );

  static const bool useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: false,
  );

  static const String gutendexHost = String.fromEnvironment(
    'GUTENDEX_HOST',
    defaultValue: 'gutendex.com',
  );
}
