import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/features/catalogue/models/book_details.dart';
import 'package:litbook/features/catalogue/models/catalogue_result.dart';
import 'package:litbook/features/catalogue/repositories/catalogue_repository.dart';
import 'package:litbook/features/catalogue/repositories/fake_catalogue_repository.dart';

import '../../../helpers/catalogue_test_app.dart';

class CountingCatalogueRepository implements CatalogueRepository {
  final FakeCatalogueRepository _fake = FakeCatalogueRepository();

  final List<String> queries = [];
  final List<String> filters = [];

  @override
  Future<CatalogueResult> search({String query = '', String searchBy = 'all'}) {
    queries.add(query);
    filters.add(searchBy);

    return _fake.search(query: query, searchBy: searchBy);
  }

  @override
  Future<BookDetails> getById(String id) {
    return _fake.getById(id);
  }
}

void main() {
  testWidgets('Rapid typing sends only one search request', (tester) async {
    final repository = CountingCatalogueRepository();

    await tester.pumpWidget(CatalogueTestApp(repository: repository));
    await tester.pumpAndSettle();

    repository.queries.clear();

    final field = find.byType(TextField);

    await tester.enterText(field, 'A');
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(field, 'Al');
    await tester.pump(const Duration(milliseconds: 100));

    await tester.enterText(field, 'Alice');
    await tester.pump(const Duration(milliseconds: 499));

    expect(repository.queries, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(repository.queries, ['Alice']);
    expect(find.text('1 books'), findsOneWidget);
    expect(find.text('Alice in Wonderland'), findsWidgets);
  });

  testWidgets('Manual submission cancels pending debounce', (tester) async {
    final repository = CountingCatalogueRepository();

    await tester.pumpWidget(CatalogueTestApp(repository: repository));
    await tester.pumpAndSettle();

    repository.queries.clear();

    await tester.enterText(find.byType(TextField), 'Alice');

    await tester.testTextInput.receiveAction(TextInputAction.search);

    await tester.pumpAndSettle();

    expect(repository.queries, ['Alice']);

    await tester.pump(const Duration(milliseconds: 600));

    expect(repository.queries, ['Alice']);
  });

  testWidgets('Closing the screen cancels pending search', (tester) async {
    final repository = CountingCatalogueRepository();

    await tester.pumpWidget(CatalogueTestApp(repository: repository));
    await tester.pumpAndSettle();

    repository.queries.clear();

    await tester.enterText(find.byType(TextField), 'Alice');

    await tester.pumpWidget(const SizedBox.shrink());

    await tester.pump(const Duration(milliseconds: 600));

    expect(repository.queries, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Changing filter cancels pending debounce', (tester) async {
    final repository = CountingCatalogueRepository();

    await tester.pumpWidget(CatalogueTestApp(repository: repository));
    await tester.pumpAndSettle();

    repository.queries.clear();
    repository.filters.clear();

    await tester.enterText(find.byType(TextField), 'Jane Austen');

    await tester.tap(find.widgetWithText(ChoiceChip, 'Author'));
    await tester.pumpAndSettle();

    expect(repository.queries, ['Jane Austen']);
    expect(repository.filters, ['author']);

    await tester.pump(const Duration(milliseconds: 600));

    expect(repository.queries, ['Jane Austen']);
    expect(find.text('Pride and Prejudice'), findsWidgets);
  });
}
