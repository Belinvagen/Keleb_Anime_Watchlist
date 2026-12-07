import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/ui/common/anime_card.dart';
import 'package:anime_watchlist/ui/navigation/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/fake_entries_repository.dart';
import '../../helpers/pump_app.dart';

/// Opens the app, then the detail page of [id].
Future<void> _openDetail(
  WidgetTester tester,
  FakeAnimeRepository repository, {
  int id = 1,
  FakeEntriesRepository? entries,
}) async {
  final container = await pumpApp(
    tester,
    animeRepository: repository,
    entriesRepository: entries,
  );
  container.read(routerProvider).push(AppRoutes.anime(id));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the title and synopsis from the repository',
      (tester) async {
    final repository = FakeAnimeRepository(cached: [anime(1, title: 'Frieren')])
      ..details[1] = anime(
        1,
        title: 'Frieren',
        synopsis: 'An elf mage outlives her party.',
      );

    await _openDetail(tester, repository);

    expect(repository.refreshAnimeCount, 1);
    expect(find.text('Frieren'), findsNWidgets(2)); // app bar and body
    expect(find.text('An elf mage outlives her party.'), findsOneWidget);
    expect(find.text('TV · 12 episodes · 2026'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Poster of Frieren')), findsOneWidget);
    expect(find.text('Add to list'), findsOneWidget);
  });

  testWidgets('shows "Edit entry" and a summary when on the list',
      (tester) async {
    final repository = FakeAnimeRepository(cached: [anime(1)]);
    final entries = FakeEntriesRepository(
      entries: [
        const ListEntry(
          animeId: 1,
          status: WatchStatus.watching,
          episodesWatched: 3,
          rating: 8,
        ),
      ],
    );

    await _openDetail(tester, repository, entries: entries);

    expect(find.text('Edit entry'), findsOneWidget);
    expect(find.text('Add to list'), findsNothing);
    expect(
      find.text('On your list: Watching · 3 / 12 episodes · rated 8'),
      findsOneWidget,
    );
  });

  testWidgets('the button opens the entry form for this anime', (tester) async {
    await _openDetail(tester, FakeAnimeRepository(cached: [anime(7)]), id: 7);

    await tester.tap(find.text('Add to list'));
    await tester.pumpAndSettle();

    expect(find.text('Entry form for anime 7'), findsOneWidget);
  });

  testWidgets('shows an error with retry when nothing is cached',
      (tester) async {
    final repository = FakeAnimeRepository()
      ..refreshAnimeError = const NetworkException();

    await _openDetail(tester, repository, id: 5);

    expect(find.text('No internet connection.'), findsOneWidget);

    repository
      ..refreshAnimeError = null
      ..details[5] = anime(5, title: 'Loaded later');
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.refreshAnimeCount, 2);
    expect(find.text('Loaded later'), findsWidgets);
  });

  testWidgets('keeps the cached anime and shows a banner when offline',
      (tester) async {
    final repository = FakeAnimeRepository(cached: [anime(1, title: 'Cached')])
      ..refreshAnimeError = const NetworkException();

    await _openDetail(tester, repository);

    expect(find.text('Cached'), findsWidgets);
    expect(find.textContaining('Showing saved data'), findsOneWidget);
    expect(find.text('No synopsis available.'), findsOneWidget);
  });

  testWidgets('a long synopsis expands with "Show more"', (tester) async {
    final long = List.filled(80, 'Long synopsis sentence.').join(' ');
    final repository = FakeAnimeRepository(cached: [anime(1, synopsis: long)]);

    await _openDetail(tester, repository);

    Text synopsis() => tester.widget<Text>(find.text(long));
    expect(synopsis().maxLines, 5);

    await tester.ensureVisible(find.text('Show more'));
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();

    expect(synopsis().maxLines, isNull);
    expect(find.text('Show less'), findsOneWidget);
  });

  testWidgets('the Discover card and the detail poster share a Hero tag',
      (tester) async {
    final repository = FakeAnimeRepository()..nextFeed = [anime(3)];
    await pumpApp(tester, animeRepository: repository);

    Finder hero() => find.byWidgetPredicate(
          (w) => w is Hero && w.tag == posterHeroTag(3),
        );
    expect(hero(), findsOneWidget);

    await tester.tap(find.byType(AnimeCard));
    await tester.pumpAndSettle();

    // The detail page is on top and its poster uses the same tag (the
    // Discover page underneath still has its own, so at least one).
    expect(find.text('Add to list'), findsOneWidget);
    expect(hero(), findsWidgets);
  });
}
