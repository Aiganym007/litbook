import 'package:flutter/material.dart';

import '../api/api_exception.dart';

class ErrorView extends StatelessWidget {
  final ApiException error;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.error, required this.onRetry});

  String get message => switch (error) {
    NoConnectionException() => 'No internet connection. Please try again.',
    UnauthorizedException() => 'Your session is no longer valid.',
    NotFoundException() => 'The requested item was not found.',
    ClientException(:final statusCode) => 'Request failed ($statusCode).',
    ServerException(:final statusCode) =>
      'Server error ($statusCode). Please try again.',
    BadResponseException() => 'The server returned invalid data.',
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 52),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
