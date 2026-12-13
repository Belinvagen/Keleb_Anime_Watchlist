import 'package:anime_watchlist/data/repository/anime_repository.dart';
import 'package:anime_watchlist/data/repository/entries_repository.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_anime_repository.dart';
import 'fake_background_work.dart';
import 'fake_entries_repository.dart';

/// A [ProviderContainer] wired with fakes, for unit tests of state holders
/// (no widgets). Disposed automatically after the test.
Future<ProviderContainer> createContainer({
  AnimeRepository? anime,
  EntriesRepository? entries,
  Map<String, Object> prefs = const {},
  DateTime Function()? clock,
  FakeEpisodeCheckScheduler? scheduler,
  FakeEpisodeNotifications? notifications,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPrefs),
      animeRepositoryProvider.overrideWithValue(anime ?? FakeAnimeRepository()),
      entriesRepositoryProvider
          .overrideWithValue(entries ?? FakeEntriesRepository()),
      if (clock != null) clockProvider.overrideWithValue(clock),
      episodeCheckSchedulerProvider
          .overrideWithValue(scheduler ?? FakeEpisodeCheckScheduler()),
      episodeNotificationsProvider
          .overrideWithValue(notifications ?? FakeEpisodeNotifications()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Keeps an auto-dispose [provider] alive for the whole test (in the app a
/// screen watching it does that) and returns a function reading its state.
T Function() keepAlive<T>(
  ProviderContainer container,
  ProviderListenable<T> provider,
) {
  final sub = container.listen(provider, (_, __) {});
  addTearDown(sub.close);
  return sub.read;
}
