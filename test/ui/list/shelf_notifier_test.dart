import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/ui/common/ui_state.dart';
import 'package:anime_watchlist/ui/list/shelf_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_entries_repository.dart';
import '../../helpers/test_container.dart';

List<int> _ids(UiState<List<EntryWithAnime>> state) => switch (state) {
      UiData(:final value) => [for (final e in value) e.anime.id],
      _ => const [],
    };

void main() {
  late FakeEntriesRepository entries;

  setUp(() {
    entries = FakeEntriesRepository(entries: const [
      ListEntry(animeId: 1, status: WatchStatus.watching),
      ListEntry(animeId: 2, status: WatchStatus.watching),
      ListEntry(animeId: 3, status: WatchStatus.completed),
    ]);
  });

  test('each shelf shows only its own status', () async {
    final container = await createContainer(entries: entries);
    final watching = keepAlive(container, shelfProvider(WatchStatus.watching));
    final completed =
        keepAlive(container, shelfProvider(WatchStatus.completed));
    final planned = keepAlive(container, shelfProvider(WatchStatus.planned));
    await pumpEventQueue();

    expect(_ids(watching()), unorderedEquals([1, 2]));
    expect(_ids(completed()), [3]);
    expect(planned(), isA<UiEmpty<dynamic>>());
  });

  test('delete hides the row at once and returns the entry for Undo', () async {
    final container = await createContainer(entries: entries);
    final state = keepAlive(container, shelfProvider(WatchStatus.watching));
    await pumpEventQueue();
    final notifier =
        container.read(shelfProvider(WatchStatus.watching).notifier);
    final item = (state() as UiData<List<EntryWithAnime>>)
        .value
        .firstWhere((e) => e.anime.id == 1);

    final pending = notifier.delete(item);
    // Hidden before the database write has finished.
    expect(_ids(state()), [2]);

    final removed = await pending;
    expect(removed.animeId, 1);
    expect(entries.deleted, [1]);
  });

  test('restore (Undo) brings the entry back', () async {
    final container = await createContainer(entries: entries);
    final state = keepAlive(container, shelfProvider(WatchStatus.watching));
    await pumpEventQueue();
    final notifier =
        container.read(shelfProvider(WatchStatus.watching).notifier);
    final item = (state() as UiData<List<EntryWithAnime>>).value.first;

    final entry = await notifier.delete(item);
    await pumpEventQueue();
    await notifier.restore(entry);
    await pumpEventQueue();

    expect(_ids(state()), unorderedEquals([1, 2]));
  });
}
