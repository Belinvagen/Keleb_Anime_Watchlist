import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:anime_watchlist/app.dart';
import 'package:anime_watchlist/di/providers.dart';

void main() {
  testWidgets('app starts and shows the title', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const AnimeWatchlistApp(),
      ),
    );

    expect(find.text('Anime Watchlist'), findsOneWidget);
  });
}
