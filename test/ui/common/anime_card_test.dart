import 'package:anime_watchlist/data/model/anime.dart';
import 'package:anime_watchlist/ui/common/anime_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _anime = Anime(
  id: 9,
  title: 'Sousou no Frieren',
  titleEnglish: 'Frieren',
  type: 'TV',
  episodes: 28,
  year: 2023,
  status: 'Finished Airing',
  score: 9.31,
);

Future<void> _pump(
  WidgetTester tester, {
  Anime anime = _anime,
  Object? heroTag,
  bool selected = false,
  VoidCallback? onTap,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AnimeCard(
          anime: anime,
          heroTag: heroTag,
          selected: selected,
          onTap: onTap ?? () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows title, info line, status and score', (tester) async {
    await _pump(tester);

    expect(find.text('Frieren'), findsOneWidget);
    expect(find.text('TV · 28 eps · 2023'), findsOneWidget);
    expect(find.text('Finished Airing'), findsOneWidget);
    expect(find.text('9.31'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Poster of Frieren')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Score 9.31')), findsOneWidget);
  });

  testWidgets('a movie with one episode says "1 ep"', (tester) async {
    await _pump(
      tester,
      anime: const Anime(id: 3, title: 'Movie', type: 'Movie', episodes: 1),
    );

    expect(find.text('Movie · 1 ep'), findsOneWidget);
  });

  testWidgets('tapping calls onTap', (tester) async {
    var taps = 0;
    await _pump(tester, onTap: () => taps++);

    await tester.tap(find.byType(AnimeCard));
    expect(taps, 1);
  });

  testWidgets('wraps the poster in a Hero only when a tag is given',
      (tester) async {
    await _pump(tester);
    expect(find.byType(Hero), findsNothing);

    await _pump(tester, heroTag: posterHeroTag(9));
    final hero = tester.widget<Hero>(find.byType(Hero));
    expect(hero.tag, 'anime-poster-9');
  });

  testWidgets('selected cards are tinted and announced as selected',
      (tester) async {
    await _pump(tester, selected: true);

    final card = tester.widget<Card>(find.byType(Card));
    final context = tester.element(find.byType(Card));
    expect(card.color, Theme.of(context).colorScheme.secondaryContainer);
    expect(
      tester.getSemantics(find.byType(InkWell)),
      isSemantics(isSelected: true),
    );
  });
}
