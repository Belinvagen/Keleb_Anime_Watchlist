import 'package:anime_watchlist/data/local/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// A fresh in-memory database. Call `db.close()` in `tearDown`.
AppDatabase createTestDatabase() {
  // Several test databases may exist at once; that is fine in tests.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// An `anime` row with sensible defaults for tests.
AnimeTableCompanion testAnime(
  int id, {
  String? title,
  int? episodes = 12,
  String? status = 'Currently Airing',
  int? discoverOrder,
}) {
  return AnimeTableCompanion.insert(
    id: Value(id),
    title: title ?? 'Anime $id',
    episodes: Value(episodes),
    status: Value(status),
    lastFetched: DateTime(2026, 12, 1),
    discoverOrder: Value(discoverOrder),
  );
}
