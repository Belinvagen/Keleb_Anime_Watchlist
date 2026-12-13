import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const entry = ListEntry(
    animeId: 1,
    status: WatchStatus.watching,
    episodesWatched: 3,
    rating: 8,
    notes: 'Good',
  );

  test('copyWith changes only what is passed', () {
    final next = entry.copyWith(episodesWatched: 4);

    expect(next.episodesWatched, 4);
    expect(next.status, WatchStatus.watching);
    expect(next.rating, 8);
    expect(next.notes, 'Good');
  });

  test('copyWith can clear nullable fields with a function', () {
    // `rating: null` would mean "keep"; `rating: () => null` means "clear".
    final next = entry.copyWith(rating: () => null, notes: () => null);

    expect(next.rating, isNull);
    expect(next.notes, isNull);
    expect(entry.copyWith().rating, 8);
  });

  test('value equality', () {
    expect(entry, entry.copyWith());
    expect(entry, isNot(entry.copyWith(status: WatchStatus.completed)));
  });

  test('status labels are what the tabs show', () {
    expect(
      [for (final s in WatchStatus.values) s.label],
      ['Watching', 'Planned', 'Completed'],
    );
  });
}
