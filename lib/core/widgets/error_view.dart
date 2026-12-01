import 'package:flutter/material.dart';

import '../api/api_exception.dart';

class ErrorView extends StatelessWidget {
  final ApiException error;
  final VoidCallback onRetry;
  final VoidCallback? onBack;

  const ErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    this.onBack,
  });

  String get title => switch (error) {
    NoConnectionException() => 'Offline',
    UnauthorizedException() => 'Session expired',
    NotFoundException() => 'Item unavailable',
    ClientException() => 'Request failed',
    ServerException() => 'Server unavailable',
    BadResponseException() => 'Something went wrong',
  };

  String get message => switch (error) {
    NoConnectionException() => 'No internet connection. Please try again.',
    UnauthorizedException() => 'Your session is no longer valid.',
    NotFoundException() => 'The requested item is gone or unavailable.',
    ClientException(:final statusCode) => 'Request failed ($statusCode).',
    ServerException(:final statusCode) =>
      'Server error ($statusCode). Please try again.',
    BadResponseException() => 'The server returned invalid data.',
  };

  IconData get errorIcon => switch (error) {
    NoConnectionException() => Icons.wifi_off,
    UnauthorizedException() => Icons.lock_outline,
    NotFoundException() => Icons.search_off,
    ClientException() => Icons.error_outline,
    ServerException() => Icons.cloud_off_outlined,
    BadResponseException() => Icons.warning_amber_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final goBack = error is NotFoundException && onBack != null;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(errorIcon, size: 52),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: goBack ? onBack : onRetry,
              icon: Icon(goBack ? Icons.arrow_back : Icons.refresh),
              label: Text(goBack ? 'Go back' : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
