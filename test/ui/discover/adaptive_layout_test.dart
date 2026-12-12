import 'package:anime_watchlist/ui/common/anime_card.dart';
import 'package:anime_watchlist/ui/entry/entry_screen.dart';
import 'package:anime_watchlist/ui/detail/detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/screen_size.dart';

const _hint = 'Select an anime to see its details';

FakeAnimeRepository _repository() => FakeAnimeRepository()
  ..nextFeed = [
    anime(1, title: 'Frieren', synopsis: 'An elf mage travels on.'),
    anime(2, title: 'Dandadan'),
  ];

AnimeCard _card(WidgetTester tester, String title) =>
    tester.widget(find.widgetWithText(AnimeCard, title));

void main() {
  testWidgets('at 900 dp wide both panes are visible', (tester) async {
    setScreenSize(tester, 900);
    await pumpApp(tester, animeRepository: _repository());

    // List on the left, empty detail pane on the right.
    expect(find.byType(AnimeCard), findsNWidgets(2));
    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(find.text(_hint), findsOneWidget);

    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();

    // The detail shows next to the list, without leaving Discover.
    expect(find.byType(DetailScreen), findsNothing);
    expect(find.byType(AnimeCard), findsNWidgets(2));
    expect(find.text('An elf mage travels on.'), findsOneWidget);
    expect(find.text('Add to list'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(_card(tester, 'Frieren').selected, isTrue);
    expect(_card(tester, 'Dandadan').selected, isFalse);

    // Picking another anime replaces the pane.
    await tester.tap(find.text('Dandadan'));
    await tester.pumpAndSettle();

    expect(find.text('An elf mage travels on.'), findsNothing);
    expect(find.text('Dandadan'), findsNWidgets(2)); // card + pane title
    expect(_card(tester, 'Dandadan').selected, isTrue);
  });

  testWidgets('at 400 dp only the list, and tapping opens the detail page',
      (tester) async {
    setScreenSize(tester, 400);
    await pumpApp(tester, animeRepository: _repository());

    expect(find.byType(AnimeCard), findsNWidgets(2));
    expect(find.byType(VerticalDivider), findsNothing);
    expect(find.text(_hint), findsNothing);

    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailScreen), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('the selection survives going narrow and wide again',
      (tester) async {
    setScreenSize(tester, 900);
    await pumpApp(tester, animeRepository: _repository());
    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();

    setScreenSize(tester, 400);
    await tester.pumpAndSettle();
    expect(find.text('An elf mage travels on.'), findsNothing);

    setScreenSize(tester, 900);
    await tester.pumpAndSettle();
    expect(find.text('An elf mage travels on.'), findsOneWidget);
  });

  testWidgets('a phone turned to landscape switches to two panes',
      (tester) async {
    // 1080 x 2280 px at 3x = 360 x 760 dp portrait, 760 x 360 dp landscape.
    tester.view
      ..physicalSize = const Size(1080, 2280)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pumpApp(tester, animeRepository: _repository());
    expect(find.text(_hint), findsNothing);

    tester.view.physicalSize = const Size(2280, 1080);
    await tester.pumpAndSettle();
    expect(find.text(_hint), findsOneWidget);
  });

  testWidgets('Add to list in the pane opens the entry form', (tester) async {
    setScreenSize(tester, 900);
    await pumpApp(tester, animeRepository: _repository());

    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();
    // The pane has no Hero, so this push can't clash with the card's Hero.
    await tester.tap(find.text('Add to list'));
    await tester.pumpAndSettle();

    expect(find.byType(EntryScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
