import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/fake_entries_repository.dart';
import '../../helpers/pump_app.dart';

Future<FakeEntriesRepository> _openList(
  WidgetTester tester,
  List<ListEntry> entries,
) async {
  final shows = [anime(1, title: 'Frieren'), anime(2, title: 'Dandadan')];
  final repository = FakeEntriesRepository(entries: entries, anime: shows);
  // The same anime are in the Discover feed too, so the hidden Discover tab
  // has Heroes with the same tags (checks TabBranchContainer's HeroMode).
  await pumpApp(
    tester,
    animeRepository: FakeAnimeRepository(cached: shows),
    entriesRepository: repository,
  );
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('My List'),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

/// Text inside My List rows only (Discover is alive offstage).
Finder _inList(String text) =>
    find.descendant(of: find.byType(ListTile), matching: find.text(text));

void main() {
  const watching = ListEntry(
    animeId: 1,
    status: WatchStatus.watching,
    episodesWatched: 3,
    rating: 9,
  );
  const planned = ListEntry(animeId: 2, status: WatchStatus.planned);

  testWidgets('each tab shows only its own entries', (tester) async {
    await _openList(tester, [watching, planned]);

    expect(_inList('Frieren'), findsOneWidget);
    expect(find.text('3 / 12 episodes · rated 9/10'), findsOneWidget);
    expect(_inList('Dandadan'), findsNothing);

    await tester.tap(find.widgetWithText(Tab, 'Planned'));
    await tester.pumpAndSettle();
    expect(_inList('Dandadan'), findsOneWidget);

    await tester.tap(find.widgetWithText(Tab, 'Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing in Completed yet'), findsOneWidget);
  });

  testWidgets('swipe deletes and Undo brings the entry back', (tester) async {
    final repository = await _openList(tester, [watching]);

    await tester.drag(_inList('Frieren'), const Offset(-600, 0));
    await tester.pumpAndSettle();

    expect(repository.deleted, [1]);
    expect(find.text('Removed Frieren'), findsOneWidget);
    expect(find.text('Nothing in Watching yet'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(_inList('Frieren'), findsOneWidget);
  });

  testWidgets('the edit button opens the form', (tester) async {
    await _openList(tester, [watching]);

    await tester.tap(find.byTooltip('Edit entry for Frieren'));
    await tester.pumpAndSettle();

    expect(find.text('Edit entry'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
  });

  testWidgets('tapping a row opens the detail page', (tester) async {
    await _openList(tester, [watching]);

    await tester.tap(_inList('Frieren'));
    await tester.pumpAndSettle();

    expect(find.text('Edit entry'), findsOneWidget); // detail button
    expect(find.text('On your list: Watching · 3 / 12 episodes · rated 9'),
        findsOneWidget);
  });
}
