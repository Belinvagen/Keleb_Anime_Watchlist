import 'dart:async';

import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/ui/common/ui_state.dart';
import 'package:anime_watchlist/ui/discover/discover_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/test_container.dart';

List<int> _ids(DiscoverState state) => switch (state.feed) {
      UiData(:final value) => [for (final a in value) a.id],
      _ => const [],
    };

void main() {
  test('loads, then shows the fresh feed', () async {
    final repository = FakeAnimeRepository()..nextFeed = [anime(1), anime(2)];
    final container = await createContainer(anime: repository);
    final state = keepAlive(container, discoverProvider);

    expect(state().feed, isA<UiLoading<dynamic>>());
    await pumpEventQueue();

    expect(_ids(state()), [1, 2]);
    expect(state().isRefreshing, isFalse);
    expect(state().offlineMessage, isNull);
  });

  test('nothing cached and the refresh fails: error, then Retry works',
      () async {
    final repository = FakeAnimeRepository()
      ..refreshError = const NetworkException();
    final container = await createContainer(anime: repository);
    final state = keepAlive(container, discoverProvider);
    await pumpEventQueue();

    expect(state().feed, isA<UiError<dynamic>>());
    expect((state().feed as UiError).message, 'No internet connection.');

    repository
      ..refreshError = null
      ..nextFeed = [anime(5)];
    await container.read(discoverProvider.notifier).refresh();

    expect(_ids(state()), [5]);
  });

  test('cached feed and a failed refresh: data plus an offline message',
      () async {
    final repository = FakeAnimeRepository(cached: [anime(1)])
      ..refreshError = const RateLimitedException();
    final container = await createContainer(anime: repository);
    final state = keepAlive(container, discoverProvider);
    await pumpEventQueue();

    expect(_ids(state()), [1]);
    expect(state().offlineMessage, contains('Too many requests'));
  });

  test('a successful refresh with no anime is the empty state', () async {
    final container = await createContainer(
      anime: FakeAnimeRepository()..nextFeed = [],
    );
    final state = keepAlive(container, discoverProvider);
    await pumpEventQueue();

    expect(state().feed, isA<UiEmpty<dynamic>>());
  });

  test('refresh while one is running joins it (one request)', () async {
    final gate = Completer<void>();
    final repository = FakeAnimeRepository()
      ..refreshGate = gate
      ..nextFeed = [anime(1)];
    final container = await createContainer(anime: repository);
    final state = keepAlive(container, discoverProvider);
    final notifier = container.read(discoverProvider.notifier);

    final a = notifier.refresh();
    final b = notifier.refresh();
    expect(state().isRefreshing, isTrue);

    gate.complete();
    await Future.wait([a, b]);
    expect(repository.refreshCount, 1);
    expect(state().isRefreshing, isFalse);
  });

  test('refreshIfStale waits 5 minutes after a successful refresh', () async {
    var now = DateTime(2026, 12, 13, 12);
    final repository = FakeAnimeRepository()..nextFeed = [anime(1)];
    final container =
        await createContainer(anime: repository, clock: () => now);
    keepAlive(container, discoverProvider);
    final notifier = container.read(discoverProvider.notifier);
    await pumpEventQueue();
    expect(repository.refreshCount, 1);

    now = now.add(const Duration(minutes: 4));
    expect(notifier.refreshIfStale(), isFalse);

    now = now.add(const Duration(minutes: 2));
    expect(notifier.refreshIfStale(), isTrue);
    await pumpEventQueue();
    expect(repository.refreshCount, 2);
  });
}
