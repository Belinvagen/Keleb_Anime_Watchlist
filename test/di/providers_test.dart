import 'package:anime_watchlist/data/remote/jikan_api.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_jikan_api.dart';
import '../helpers/test_database.dart';

void main() {
  test('repositories are built from overridden dependencies', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = createTestDatabase();
    final api = FakeJikanApi()..seasonNow = [dto(1), dto(2)];

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        jikanApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final repository = container.read(animeRepositoryProvider);
    await repository.refreshDiscover();

    expect(api.calls, ['seasonNow']);
    expect(await repository.watchDiscover().first, hasLength(2));
    expect(container.read(settingsRepositoryProvider).wifiOnlySync, isFalse);
    expect(container.read(entriesRepositoryProvider), isNotNull);
  });

  test('the real JikanApi is created by default', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(jikanApiProvider), isA<JikanApi>());
  });
}
