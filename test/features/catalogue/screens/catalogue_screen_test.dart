import 'package:flutter_test/flutter_test.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/features/catalogue/repositories/fake_catalogue_repository.dart';

import '../../../helpers/catalogue_test_app.dart';

void main() {
  testWidgets('Catalogue displays server error and retries', (tester) async {
    final repository = FakeCatalogueRepository(
      failure: const ServerException(503),
    );

    await tester.pumpWidget(CatalogueTestApp(repository: repository));

    await tester.pumpAndSettle();

    expect(find.text('Server error (503). Please try again.'), findsOneWidget);

    expect(find.text('Retry'), findsOneWidget);

    repository.failure = null;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('4 books'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('Catalogue displays offline error', (tester) async {
    final repository = FakeCatalogueRepository(
      failure: const NoConnectionException(),
    );

    await tester.pumpWidget(CatalogueTestApp(repository: repository));

    await tester.pumpAndSettle();

    expect(
      find.text('No internet connection. Please try again.'),
      findsOneWidget,
    );

    expect(find.text('Retry'), findsOneWidget);
  });
}
