import 'package:anime_watchlist/ui/navigation/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/pump_app.dart';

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
    await pumpApp(tester);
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
    final container = await pumpApp(
      tester,
      animeRepository: FakeAnimeRepository(cached: [anime(1)]),
    );

    container.read(routerProvider).push(AppRoutes.anime(1));
    await tester.pumpAndSettle();
    expect(find.text('Anime 1'), findsWidgets);
    expect(find.text('Add to list'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_appBarTitle('Discover'), findsOneWidget);
  });

  testWidgets('entry route gets its argument', (tester) async {
    final container = await pumpApp(
      tester,
      animeRepository: FakeAnimeRepository(cached: [anime(1)]),
    );

    container.read(routerProvider).push(AppRoutes.entry(1));
    await tester.pumpAndSettle();

    expect(find.text('Anime 1'), findsOneWidget);
    expect(find.text('Add to list'), findsWidgets);
  });

  testWidgets('a non-numeric id shows the not-found screen', (tester) async {
    final container = await pumpApp(tester);

    container.read(routerProvider).push('/anime/abc');
    await tester.pumpAndSettle();

    expect(find.text('This page does not exist.'), findsOneWidget);
  });
}
