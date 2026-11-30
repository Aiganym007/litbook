sealed class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

final class NoConnectionException extends ApiException {
  const NoConnectionException()
    : super('No internet connection or request timed out.');
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('You are not authorized.');
}

final class NotFoundException extends ApiException {
  const NotFoundException() : super('The requested resource was not found.');
}

final class ClientException extends ApiException {
  final int statusCode;

  const ClientException(this.statusCode)
    : super('Request failed with status $statusCode.');
}

final class ServerException extends ApiException {
  final int statusCode;

  const ServerException(this.statusCode) : super('Server error: $statusCode.');
}

final class BadResponseException extends ApiException {
  const BadResponseException([
    super.message = 'Invalid response from the server.',
  ]);
}
