import 'dart:async';

import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:anime_watchlist/ui/common/ui_state.dart';
import 'package:anime_watchlist/ui/discover/search_notifier.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';

/// Runs [body] under a fake clock with a container wired to [repository].
void _withSearch(
  FakeAnimeRepository repository,
  void Function(FakeAsync async, ProviderContainer container) body,
) {
  fakeAsync((async) {
    final container = ProviderContainer(
      overrides: [animeRepositoryProvider.overrideWithValue(repository)],
    );
    body(async, container);
    container.dispose();
  });
}

void main() {
  const wait = SearchNotifier.debounce;

  test('three quick keystrokes cause one API call', () {
    final repository = FakeAnimeRepository()
      ..searchResults['fri'] = [anime(1, title: 'Frieren')];

    _withSearch(repository, (async, container) {
      final notifier = container.read(searchProvider.notifier);

      notifier.setQuery('f');
      async.elapse(const Duration(milliseconds: 100));
      notifier.setQuery('fr');
      async.elapse(const Duration(milliseconds: 100));
      notifier.setQuery('fri');

      // Not yet: the last keystroke was less than 400 ms ago.
      async.elapse(wait - const Duration(milliseconds: 1));
      expect(repository.searches, isEmpty);

      async.elapse(const Duration(milliseconds: 1));
      async.flushMicrotasks();

      expect(repository.searches, ['fri']);
      final state = container.read(searchProvider);
      expect(state.results!.single.title, 'Frieren');
      expect(state.view, isA<UiData<dynamic>>());
    });
  });

  test('old results stay on screen until the new ones arrive', () {
    final repository = FakeAnimeRepository()
      ..searchResults['naruto'] = [anime(1, title: 'Naruto')]
      ..searchResults['naruto shippuden'] = [anime(2, title: 'Shippuden')];

    _withSearch(repository, (async, container) {
      final notifier = container.read(searchProvider.notifier);
      notifier.setQuery('naruto');
      async.elapse(wait);
      async.flushMicrotasks();

      repository.searchGate = Completer<void>();
      notifier.setQuery('naruto shippuden');
      async.elapse(wait);
      async.flushMicrotasks();

      var state = container.read(searchProvider);
      expect(state.isLoading, isTrue);
      expect(state.results!.single.title, 'Naruto'); // still the old ones

      repository.searchGate!.complete();
      async.flushMicrotasks();

      state = container.read(searchProvider);
      expect(state.isLoading, isFalse);
      expect(state.results!.single.title, 'Shippuden');
    });
  });

  test('a response for an outdated query is ignored', () {
    final repository = FakeAnimeRepository()
      ..searchResults['one'] = [anime(1, title: 'One Piece')]
      ..searchResults['bleach'] = [anime(2, title: 'Bleach')];

    _withSearch(repository, (async, container) {
      // Created inside the fake zone so its callbacks run on the fake clock.
      repository.searchGate = Completer<void>();
      final notifier = container.read(searchProvider.notifier);
      notifier.setQuery('one');
      async.elapse(wait); // request for "one" is now running

      notifier.setQuery('bleach');
      repository.searchGate!.complete(); // "one" answers late
      async.flushMicrotasks();
      expect(container.read(searchProvider).results, isNull);

      async.elapse(wait);
      async.flushMicrotasks();
      expect(container.read(searchProvider).results!.single.title, 'Bleach');
      expect(repository.searches, ['one', 'bleach']);
    });
  });

  test('queries shorter than 2 characters are not sent', () {
    final repository = FakeAnimeRepository();

    _withSearch(repository, (async, container) {
      container.read(searchProvider.notifier).setQuery(' a ');
      async.elapse(const Duration(seconds: 2));

      expect(repository.searches, isEmpty);
      final state = container.read(searchProvider);
      expect(state.isTooShort, isTrue);
      expect(state.view, isA<UiEmpty<dynamic>>());
    });
  });

  test('clearing the field returns to the feed', () {
    final repository = FakeAnimeRepository()
      ..searchResults['frieren'] = [anime(1)];

    _withSearch(repository, (async, container) {
      final notifier = container.read(searchProvider.notifier);
      notifier.setQuery('frieren');
      async.elapse(wait);
      async.flushMicrotasks();

      notifier.clear();

      final state = container.read(searchProvider);
      expect(state.isActive, isFalse);
      expect(state.results, isNull);
    });
  });

  test('HTTP 429 shows a readable error and retry searches again', () {
    final repository = FakeAnimeRepository()
      ..searchError = const RateLimitedException()
      ..searchResults['frieren'] = [anime(1, title: 'Frieren')];

    _withSearch(repository, (async, container) {
      final notifier = container.read(searchProvider.notifier);
      notifier.setQuery('frieren');
      async.elapse(wait);
      async.flushMicrotasks();

      final failed = container.read(searchProvider).view;
      expect(failed, isA<UiError<dynamic>>());
      expect(
        (failed as UiError).message,
        'Too many requests. Please wait a moment and try again.',
      );

      repository.searchError = null;
      notifier.retry();
      async.flushMicrotasks();

      expect(repository.searches, ['frieren', 'frieren']);
      expect(container.read(searchProvider).results!.single.title, 'Frieren');
    });
  });
}
