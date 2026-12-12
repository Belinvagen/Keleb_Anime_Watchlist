import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/local/anime_dao.dart';
import '../data/local/app_database.dart';
import '../data/local/entries_dao.dart';
import '../data/remote/dio_factory.dart';
import '../data/remote/jikan_api.dart';
import '../data/repository/anime_repository.dart';
import '../data/repository/entries_repository.dart';
import '../data/repository/settings_repository.dart';
import '../work/episode_check_scheduler.dart';
import '../work/episode_notifications.dart';

// The only place in the app where dependencies are constructed.
// Tests replace any of these with `ProviderScope(overrides: [...])`.

/// Overridden in `main()` with the real instance, and in tests with a mock one.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main() or in tests.',
  ),
);

/// The current time. Tests override it to move time forward without waiting.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

// ---- Network ----

final dioProvider = Provider<Dio>((ref) {
  final dio = createJikanDio();
  ref.onDispose(dio.close);
  return dio;
});

final jikanApiProvider = Provider<JikanApi>(
  (ref) => JikanApi(ref.watch(dioProvider)),
);

// ---- Database ----

/// One database for the whole app, closed when the provider is disposed.
/// Tests override this with `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final animeDaoProvider = Provider<AnimeDao>(
  (ref) => ref.watch(appDatabaseProvider).animeDao,
);

final entriesDaoProvider = Provider<EntriesDao>(
  (ref) => ref.watch(appDatabaseProvider).entriesDao,
);

// ---- Repositories ----

final animeRepositoryProvider = Provider<AnimeRepository>(
  (ref) => AnimeRepository(
    api: ref.watch(jikanApiProvider),
    dao: ref.watch(animeDaoProvider),
  ),
);

final entriesRepositoryProvider = Provider<EntriesRepository>(
  (ref) => EntriesRepository(dao: ref.watch(entriesDaoProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

// ---- Background work ----

/// Schedules and cancels the WorkManager episode check.
/// Tests override it with a fake that records calls.
final episodeCheckSchedulerProvider = Provider<EpisodeCheckScheduler>(
  (ref) => EpisodeCheckScheduler(),
);

/// Notification permission (Android 13+) and showing notifications.
final episodeNotificationsProvider = Provider<EpisodeNotifications>(
  (ref) => EpisodeNotifications(),
);
