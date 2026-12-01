import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/core/widgets/error_view.dart';

void main() {
  final cases = <ApiException, String>{
    const NoConnectionException(): 'Offline',
    const UnauthorizedException(): 'Session expired',
    const NotFoundException(): 'Item unavailable',
    const ClientException(400): 'Request failed',
    const ServerException(503): 'Server unavailable',
    const BadResponseException(): 'Something went wrong',
  };

  for (final entry in cases.entries) {
    testWidgets('Displays ${entry.key.runtimeType}', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(error: entry.key, onRetry: () {}),
          ),
        ),
      );

      expect(find.text(entry.value), findsOneWidget);
    });
  }

  testWidgets('Server error displays status and retries', (tester) async {
    var retries = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            error: const ServerException(503),
            onRetry: () => retries++,
          ),
        ),
      ),
    );

    expect(find.text('Server error (503). Please try again.'), findsOneWidget);

    await tester.tap(find.text('Retry'));

    expect(retries, 1);
  });

  testWidgets('Missing item provides a back action', (tester) async {
    var wentBack = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            error: const NotFoundException(),
            onRetry: () {},
            onBack: () => wentBack = true,
          ),
        ),
      ),
    );

    expect(find.text('Go back'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);

    await tester.tap(find.text('Go back'));

    expect(wentBack, isTrue);
  });

  testWidgets('Bad response hides technical details', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            error: const BadResponseException('Catalogue.docs[0].title'),
            onRetry: () {},
          ),
        ),
      ),
    );

    expect(find.text('The server returned invalid data.'), findsOneWidget);

    expect(find.textContaining('Catalogue.docs'), findsNothing);
  });
}
