import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/ui/common/ui_state.dart';
import 'package:anime_watchlist/ui/entry/entry_form_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/fake_entries_repository.dart';
import '../../helpers/test_container.dart';

void main() {
  // anime() has 12 episodes.
  late FakeEntriesRepository entries;

  setUp(() => entries = FakeEntriesRepository());

  Future<(EntryFormState Function(), EntryFormNotifier)> open(
    int id, {
    FakeAnimeRepository? repository,
  }) async {
    final container = await createContainer(
      anime: repository ?? FakeAnimeRepository(cached: [anime(id)]),
      entries: entries,
    );
    final state = keepAlive(container, entryFormProvider(id));
    await pumpEventQueue();
    return (state, container.read(entryFormProvider(id).notifier));
  }

  test('a new entry starts as Planned with 0 episodes', () async {
    final (state, _) = await open(1);

    expect(state().anime, isA<UiData<dynamic>>());
    expect(state().isEditing, isFalse);
    expect(state().status, WatchStatus.planned);
    expect(state().episodesText, '0');
    expect(state().canSave, isTrue);
  });

  test('an existing entry is prefilled', () async {
    entries = FakeEntriesRepository(entries: const [
      ListEntry(
        animeId: 1,
        status: WatchStatus.watching,
        episodesWatched: 4,
        rating: 8,
        notes: 'Great',
      ),
    ]);
    final (state, _) = await open(1);

    expect(state().isEditing, isTrue);
    expect(state().status, WatchStatus.watching);
    expect(state().episodesText, '4');
    expect(state().rating, 8);
    expect(state().notes, 'Great');
  });

  test('Completed fills in every episode', () async {
    final (state, notifier) = await open(1);

    notifier.setStatus(WatchStatus.completed);

    expect(state().episodesText, '12');
  });

  test('the − and + buttons stay between 0 and the total', () async {
    final (state, notifier) = await open(1);

    notifier.stepEpisodes(-1);
    expect(state().episodesText, '0');

    notifier.setEpisodes('11');
    notifier.stepEpisodes(1);
    notifier.stepEpisodes(1);
    expect(state().episodesText, '12');
  });

  test('too many episodes: error, Save disabled, save() refuses', () async {
    final (state, notifier) = await open(1);

    notifier.setEpisodes('13');

    expect(state().episodesError, 'This anime has only 12 episodes');
    expect(state().canSave, isFalse);
    expect(await notifier.save(), isA<SaveFailed>());
    expect(entries.saved, isEmpty);
  });

  test('save writes the entry; blank notes become null', () async {
    final (_, notifier) = await open(1);
    notifier
      ..setStatus(WatchStatus.watching)
      ..setEpisodes('3')
      ..setRating(9)
      ..setNotes('   ');

    final result = await notifier.save();

    expect(result, isA<Saved>());
    expect((result as Saved).wasNew, isTrue);
    expect(
      entries.saved.single,
      const ListEntry(
        animeId: 1,
        status: WatchStatus.watching,
        episodesWatched: 3,
        rating: 9,
      ),
    );
  });

  test('anime not cached and the fetch fails: error; retry loads it',
      () async {
    final repository = FakeAnimeRepository()
      ..refreshAnimeError = const NetworkException();
    final (state, notifier) = await open(5, repository: repository);

    expect(state().anime, isA<UiError<dynamic>>());

    repository
      ..refreshAnimeError = null
      ..details[5] = anime(5);
    await notifier.retry();

    expect(state().anime, isA<UiData<dynamic>>());
  });
}
