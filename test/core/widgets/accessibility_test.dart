import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/core/widgets/empty_view.dart';
import 'package:litbook/core/widgets/error_view.dart';

Widget largeTextApp(Widget child) {
  return MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(320, 480),
        textScaler: TextScaler.linear(3),
      ),
      child: Scaffold(
        body: Center(child: SizedBox(width: 320, height: 280, child: child)),
      ),
    ),
  );
}

void main() {
  testWidgets('Empty view supports large text', (tester) async {
    await tester.pumpWidget(
      largeTextApp(
        EmptyView(
          message: 'No books found. Try another search.',
          actionLabel: 'Clear search',
          onAction: () {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('Offline error supports large text', (tester) async {
    await tester.pumpWidget(
      largeTextApp(
        ErrorView(error: const NoConnectionException(), onRetry: () {}),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('Server error supports large text', (tester) async {
    await tester.pumpWidget(
      largeTextApp(
        ErrorView(error: const ServerException(503), onRetry: () {}),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
