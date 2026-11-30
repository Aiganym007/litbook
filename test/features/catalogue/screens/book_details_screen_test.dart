import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/features/catalogue/models/book.dart';
import 'package:litbook/features/catalogue/models/book_details.dart';
import 'package:litbook/features/catalogue/screens/book_details_screen.dart';

void main() {
  const book = Book(
    id: 'sample-1',
    title: 'Pride and Prejudice',
    authors: ['Jane Austen'],
    firstPublishYear: 1813,
  );

  const details = BookDetails(
    id: 'sample-1',
    title: 'Pride and Prejudice',
    description: 'A classic novel by Jane Austen.',
    authors: [],
    subjects: ['Fiction'],
    covers: [],
  );

  testWidgets('Displays book details', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BookDetailsScreen(book: book, loadDetails: (_) async => details),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Book Details'), findsOneWidget);
    expect(find.text('Jane Austen'), findsOneWidget);
    expect(find.text('First published in 1813'), findsOneWidget);
    expect(find.text('A classic novel by Jane Austen.'), findsOneWidget);
  });

  testWidgets('Retry loads details after a server error', (tester) async {
    var attempts = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: BookDetailsScreen(
          book: book,
          loadDetails: (_) async {
            attempts++;

            if (attempts == 1) {
              throw const ServerException(500);
            }

            return details;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('A classic novel by Jane Austen.'), findsOneWidget);
    expect(attempts, 2);
  });
}
