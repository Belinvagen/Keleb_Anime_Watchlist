import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/ui/entry/entry_form_notifier.dart';
import 'package:anime_watchlist/ui/navigation/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/fake_entries_repository.dart';
import '../../helpers/pump_app.dart';

final _episodesField = find.byKey(const Key('episodes-field'));

/// Opens the form for anime 1 (12 episodes) on top of Discover.
Future<FakeEntriesRepository> _openForm(
  WidgetTester tester, {
  List<ListEntry> entries = const [],
}) async {
  final repository = FakeEntriesRepository(entries: entries);
  final container = await pumpApp(
    tester,
    animeRepository: FakeAnimeRepository(cached: [anime(1, title: 'Frieren')]),
    entriesRepository: repository,
  );
  container.read(routerProvider).push(AppRoutes.entry(1));
  await tester.pumpAndSettle();
  return repository;
}

Future<void> _tapSave(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a valid form calls save and closes', (tester) async {
    final repository = await _openForm(tester);

    expect(find.text('Frieren'), findsOneWidget);
    await tester.tap(find.text('Watching'));
    await tester.enterText(_episodesField, '3');
    await tester.enterText(find.byKey(const Key('notes-field')), ' Great ');
    await tester.pump();
    await _tapSave(tester, 'Add to list');

    expect(repository.saved, [
      const ListEntry(
        animeId: 1,
        status: WatchStatus.watching,
        episodesWatched: 3,
        notes: 'Great',
      ),
    ]);
    expect(find.text('Added to Watching'), findsOneWidget);
    expect(find.byKey(const Key('episodes-field')), findsNothing); // closed
  });

  testWidgets('an episode count above the total shows an error',
      (tester) async {
    final repository = await _openForm(tester);

    await tester.enterText(_episodesField, '99');
    await tester.pump();

    expect(find.text('This anime has only 12 episodes'), findsOneWidget);
    final button = find.widgetWithText(FilledButton, 'Add to list');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(repository.saved, isEmpty);
  });

  testWidgets('an empty episode count shows an error', (tester) async {
    await _openForm(tester);

    await tester.enterText(_episodesField, '');
    await tester.pump();

    expect(find.text('Enter a whole number'), findsOneWidget);
  });

  testWidgets('prefills an existing entry and saves changes', (tester) async {
    final repository = await _openForm(
      tester,
      entries: [
        const ListEntry(
          animeId: 1,
          status: WatchStatus.watching,
          episodesWatched: 5,
          rating: 7,
          notes: 'So far so good',
        ),
      ],
    );

    expect(find.text('Edit entry'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('7 / 10'), findsOneWidget);
    expect(find.text('So far so good'), findsOneWidget);

    await tester.tap(find.byTooltip('One more episode'));
    await tester.pump();
    expect(find.text('6'), findsOneWidget);

    await _tapSave(tester, 'Save changes');
    expect(repository.saved.single.episodesWatched, 6);
    expect(repository.saved.single.rating, 7);
    expect(find.text('Entry updated'), findsOneWidget);
  });

  testWidgets('choosing Completed fills in every episode', (tester) async {
    await _openForm(tester);

    await tester.tap(find.text('Completed'));
    await tester.pump();

    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('remove asks first, then deletes the entry', (tester) async {
    final repository = await _openForm(
      tester,
      entries: [const ListEntry(animeId: 1, status: WatchStatus.planned)],
    );

    await tester.tap(find.byTooltip('Remove from list'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(repository.deleted, [1]);
    expect(find.text('Removed from your list'), findsOneWidget);
  });

  group('validateEpisodes', () {
    test('accepts 0 to the total', () {
      expect(validateEpisodes('0', 12), isNull);
      expect(validateEpisodes('12', 12), isNull);
      expect(validateEpisodes(' 5 ', null), isNull);
    });

    test('rejects text, negatives and too many', () {
      expect(validateEpisodes('abc', 12), isNotNull);
      expect(validateEpisodes('-1', 12), 'Cannot be negative');
      expect(validateEpisodes('13', 12), 'This anime has only 12 episodes');
    });
  });
}
