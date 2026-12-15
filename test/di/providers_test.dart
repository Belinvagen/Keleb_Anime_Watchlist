import 'package:anime_watchlist/data/remote/kitsu_api.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_kitsu_api.dart';
import '../helpers/test_database.dart';

void main() {
  test('repositories are built from overridden dependencies', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = createTestDatabase();
    final api = FakeKitsuApi()..seasonNow = [dto(1), dto(2)];

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        kitsuApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    final repository = container.read(animeRepositoryProvider);
    await repository.refreshDiscover();

    expect(api.calls.single, startsWith('season:'));
    expect(await repository.watchDiscover().first, hasLength(2));
    expect(container.read(settingsRepositoryProvider).wifiOnlySync, isFalse);
    expect(container.read(entriesRepositoryProvider), isNotNull);
  });

  test('the real KitsuApi is created by default', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(kitsuApiProvider), isA<KitsuApi>());
  });
}
