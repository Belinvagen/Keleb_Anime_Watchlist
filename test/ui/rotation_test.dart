import 'package:anime_watchlist/ui/entry/entry_screen.dart';
import 'package:anime_watchlist/ui/navigation/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_anime_repository.dart';
import '../helpers/pump_app.dart';

/// A portrait phone screen, restored after the test.
void _portrait(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2280)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Turns the test screen sideways (a phone rotated to landscape).
Future<void> _rotate(WidgetTester tester) async {
  final size = tester.view.physicalSize;
  tester.view.physicalSize = Size(size.height, size.width);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('search text survives rotation', (tester) async {
    _portrait(tester);
    final repository = FakeAnimeRepository()
      ..searchResults['frieren'] = [anime(1, title: 'Frieren')];
    await pumpApp(tester, animeRepository: repository);

    await tester.enterText(find.byType(SearchBar), 'frieren');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await _rotate(tester);

    expect(find.text('frieren'), findsOneWidget); // still in the field
    expect(find.text('Frieren'), findsOneWidget); // results still shown
    expect(repository.searches, ['frieren']); // no second request
  });

  testWidgets('the selected My List tab survives rotation', (tester) async {
    _portrait(tester);
    await pumpApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('My List'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Completed'));
    await tester.pumpAndSettle();

    await _rotate(tester);

    expect(find.text('Nothing in Completed yet'), findsOneWidget);
  });

  testWidgets('form fields survive rotation', (tester) async {
    _portrait(tester);
    final container = await pumpApp(
      tester,
      animeRepository: FakeAnimeRepository(cached: [anime(1)]),
    );
    container.read(routerProvider).push(AppRoutes.entry(1));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('episodes-field')), '7');
    await tester.enterText(find.byKey(const Key('notes-field')), 'Rewatch');
    await tester.tap(find.text('Watching'));
    await tester.pumpAndSettle();

    await _rotate(tester);

    expect(find.text('7'), findsOneWidget);
    // Landscape is short, so scroll down to the notes field.
    await tester.scrollUntilVisible(
      find.byKey(const Key('notes-field')),
      100,
      scrollable: find
          .descendant(
            of: find.byType(EntryScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Rewatch'), findsOneWidget);
    final status = tester.widget<SegmentedButton<Object?>>(
      find.byWidgetPredicate((w) => w is SegmentedButton),
    );
    expect(status.selected.single.toString(), contains('watching'));
  });
}
