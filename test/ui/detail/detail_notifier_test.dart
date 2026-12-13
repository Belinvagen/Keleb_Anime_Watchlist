import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/ui/common/ui_state.dart';
import 'package:anime_watchlist/ui/detail/detail_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/fake_entries_repository.dart';
import '../../helpers/test_container.dart';

void main() {
  test('shows the cached anime with its list entry, then the full record',
      () async {
    final repository = FakeAnimeRepository(cached: [anime(7)])
      ..details[7] = anime(7, synopsis: 'Full text');
    final container = await createContainer(
      anime: repository,
      entries: FakeEntriesRepository(
        entries: [const ListEntry(animeId: 7, status: WatchStatus.watching)],
      ),
    );
    final state = keepAlive(container, detailProvider(7));
    await pumpEventQueue();

    final shown = state().anime as UiData;
    expect(shown.value.synopsis, 'Full text');
    expect(state().entry!.status, WatchStatus.watching);
    expect(repository.refreshAnimeCount, 1);
  });

  test('not cached and the fetch fails: error; Retry fixes it', () async {
    final repository = FakeAnimeRepository()
      ..refreshAnimeError = const NetworkException();
    final container = await createContainer(anime: repository);
    final state = keepAlive(container, detailProvider(3));
    await pumpEventQueue();

    expect(state().anime, isA<UiError<dynamic>>());

    repository
      ..refreshAnimeError = null
      ..details[3] = anime(3);
    await container.read(detailProvider(3).notifier).refresh();

    expect(state().anime, isA<UiData<dynamic>>());
  });

  test('cached and the fetch fails: data plus an offline message', () async {
    final repository = FakeAnimeRepository(cached: [anime(3)])
      ..refreshAnimeError = const ServerException(500);
    final container = await createContainer(anime: repository);
    final state = keepAlive(container, detailProvider(3));
    await pumpEventQueue();

    expect(state().anime, isA<UiData<dynamic>>());
    expect(state().offlineMessage, contains('Server error (500)'));
  });

  test('the fetch succeeds but the anime does not exist: empty state',
      () async {
    final container = await createContainer();
    final state = keepAlive(container, detailProvider(404));
    await pumpEventQueue();

    expect(state().anime, isA<UiEmpty<dynamic>>());
  });

  test('saving an entry elsewhere updates the page (database stream)',
      () async {
    final entries = FakeEntriesRepository();
    final container = await createContainer(
      anime: FakeAnimeRepository(cached: [anime(1)]),
      entries: entries,
    );
    final state = keepAlive(container, detailProvider(1));
    await pumpEventQueue();
    expect(state().entry, isNull);

    await entries.save(
      const ListEntry(animeId: 1, status: WatchStatus.planned),
    );
    await pumpEventQueue();

    expect(state().entry!.status, WatchStatus.planned);
  });
}
