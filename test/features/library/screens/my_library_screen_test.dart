import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:litbook/core/api/api_exception.dart';
import 'package:litbook/features/library/repositories/fake_library_repository.dart';
import 'package:litbook/features/library/screens/my_library_screen.dart';
import 'package:litbook/features/library/state/library_notifier.dart';
import 'package:litbook/features/library/widgets/library_item_card.dart';

Future<void> mountLibrary(
  WidgetTester tester,
  FakeLibraryRepository repository, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  await tester.binding.setSurfaceSize(size);

  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) {
        final notifier = LibraryNotifier(repository);
        unawaited(notifier.load());
        return notifier;
      },
      child: MaterialApp(
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const MyLibraryScreen(),
      ),
    ),
  );
}

void main() {
  testWidgets('Phone displays library books in one column', (tester) async {
    await mountLibrary(tester, FakeLibraryRepository(delay: Duration.zero));

    await tester.pumpAndSettle();

    final cards = find.byType(LibraryItemCard);

    expect(cards, findsWidgets);

    final first = tester.getTopLeft(cards.at(0));
    final second = tester.getTopLeft(cards.at(1));

    expect(first.dx, closeTo(second.dx, 1));
    expect(second.dy, greaterThan(first.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Wide screen displays library in two columns', (tester) async {
    await mountLibrary(
      tester,
      FakeLibraryRepository(delay: Duration.zero),
      size: const Size(900, 1000),
    );

    await tester.pumpAndSettle();

    final cards = find.byType(LibraryItemCard);

    expect(cards, findsWidgets);

    final first = tester.getTopLeft(cards.at(0));
    final second = tester.getTopLeft(cards.at(1));

    expect(first.dy, closeTo(second.dy, 1));
    expect(second.dx, greaterThan(first.dx));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Library supports large text', (tester) async {
    await mountLibrary(
      tester,
      FakeLibraryRepository(delay: Duration.zero),
      textScale: 3,
    );

    await tester.pumpAndSettle();

    expect(find.byType(LibraryItemCard), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Empty library offers Add Book action', (tester) async {
    await mountLibrary(
      tester,
      FakeLibraryRepository(initialItems: [], delay: Duration.zero),
    );

    await tester.pumpAndSettle();

    expect(find.text('Your library is empty.'), findsOneWidget);
    expect(find.text('Add Book'), findsWidgets);
  });

  testWidgets('Library shows loading then offline error and retries', (
    tester,
  ) async {
    final repository = FakeLibraryRepository(
      delay: const Duration(milliseconds: 300),
    );

    repository.failNext(const NoConnectionException());

    await mountLibrary(tester, repository);

    expect(find.byType(CircularProgressIndicator), findsWidgets);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(
      find.text('No internet connection. Please try again.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Retry'));

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.byType(LibraryItemCard), findsWidgets);
    expect(find.text('Retry'), findsNothing);
  });
}
