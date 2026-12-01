import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:anime_watchlist/app.dart';
import 'package:anime_watchlist/di/providers.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const AnimeWatchlistApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// The title shown in the top app bar (the bottom bar uses the same words).
Finder _appBarTitle(String title) => find.descendant(
      of: find.byType(AppBar),
      matching: find.text(title),
    );

Finder _tab(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

void main() {
  testWidgets('bottom bar switches between the three tabs', (tester) async {
    await _pumpApp(tester);
    expect(_appBarTitle('Discover'), findsOneWidget);

    await tester.tap(_tab('My List'));
    await tester.pumpAndSettle();
    expect(_appBarTitle('My List'), findsOneWidget);

    await tester.tap(_tab('Settings'));
    await tester.pumpAndSettle();
    expect(_appBarTitle('Settings'), findsOneWidget);
  });

  testWidgets('detail route gets its argument and back returns to the tab',
      (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Open detail (debug)'));
    await tester.pumpAndSettle();
    expect(find.text('Anime 1'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_appBarTitle('Discover'), findsOneWidget);
  });

  testWidgets('entry route gets its argument', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Open entry form (debug)'));
    await tester.pumpAndSettle();

    expect(find.text('Entry form for anime 1'), findsOneWidget);
  });
}
