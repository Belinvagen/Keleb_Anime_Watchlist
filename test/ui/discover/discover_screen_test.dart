import 'dart:async';

import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:anime_watchlist/ui/common/anime_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('shows a spinner while the first load runs', (tester) async {
    final repository = FakeAnimeRepository()..refreshGate = Completer<void>();

    await pumpApp(tester, animeRepository: repository, settle: false);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Finish the request so no timers are left running.
    repository.refreshGate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('shows the feed after a successful refresh', (tester) async {
    final repository = FakeAnimeRepository()
      ..nextFeed = [anime(1, title: 'Frieren'), anime(2, title: 'Dandadan')];

    await pumpApp(tester, animeRepository: repository);

    expect(find.byType(AnimeCard), findsNWidgets(2));
    expect(find.text('Frieren'), findsOneWidget);
    expect(find.text('Dandadan'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Poster of Frieren')), findsOneWidget);
    expect(repository.refreshCount, 1);
  });

  testWidgets('shows an error with retry when nothing is cached',
      (tester) async {
    final repository = FakeAnimeRepository()
      ..refreshError = const NetworkException();

    await pumpApp(tester, animeRepository: repository);

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    // Retry succeeds this time.
    repository
      ..refreshError = null
      ..nextFeed = [anime(1, title: 'Frieren')];
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.refreshCount, 2);
    expect(find.text('Frieren'), findsOneWidget);
    expect(find.text('No internet connection.'), findsNothing);
  });

  testWidgets('shows the empty state when the season has no anime',
      (tester) async {
    final repository = FakeAnimeRepository()..nextFeed = [];

    await pumpApp(tester, animeRepository: repository);

    expect(find.text('No anime airing right now'), findsOneWidget);
  });

  testWidgets('keeps cached data and shows a banner when offline',
      (tester) async {
    final repository = FakeAnimeRepository(cached: [anime(1, title: 'Cached')])
      ..refreshError = const NetworkException();

    await pumpApp(tester, animeRepository: repository);

    expect(find.text('Cached'), findsOneWidget);
    expect(find.textContaining('Showing saved data'), findsOneWidget);
    expect(find.text('Something went wrong'), findsNothing);
  });

  testWidgets('tapping a card opens its detail route', (tester) async {
    final repository = FakeAnimeRepository()..nextFeed = [anime(42)];

    await pumpApp(tester, animeRepository: repository);
    await tester.tap(find.byType(AnimeCard));
    await tester.pumpAndSettle();

    // Title shows in the app bar and in the page body.
    expect(find.text('Anime 42'), findsNWidgets(2));
    expect(find.text('Add to list'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
  });
}
