import 'package:flutter_test/flutter_test.dart';
import 'package:litbook/main.dart';
import 'package:litbook/features/catalogue/repositories/fake_catalogue_repository.dart';
import 'package:litbook/features/catalogue/widgets/book_card.dart';

void main() {
  testWidgets('LitBook displays the catalogue', (tester) async {
    await tester.pumpWidget(LitBookApp(repository: FakeCatalogueRepository()));

    await tester.pumpAndSettle();

    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('4 books'), findsOneWidget);
    expect(find.byType(BookCard), findsWidgets);
    expect(find.text('Pride and Prejudice'), findsWidgets);
  });
}
