import 'package:anime_watchlist/ui/common/anime_card.dart';
import 'package:anime_watchlist/data/model/list_entry.dart';
import 'package:anime_watchlist/data/model/watch_status.dart';
import 'package:anime_watchlist/ui/common/anime_poster.dart';
import 'package:anime_watchlist/ui/detail/detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/fake_entries_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/screen_size.dart';

/// Sends what Android sends for a predictive back swipe (Android 14+, on by
/// default from Android 16): start, a few progress updates, then commit.
Future<void> _backSwipe(WidgetTester tester, {bool cancel = false}) async {
  const codec = StandardMethodCodec();
  Future<void> send(String method, [Object? args]) =>
      tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.backGesture.name,
        codec.encodeMethodCall(MethodCall(method, args)),
        (_) {},
      );
  Map<String, Object?> event(double progress) => {
        'touchOffset': <double>[10 + 300 * progress, 400],
        'progress': progress,
        'swipeEdge': 0, // left edge
      };

  await send('startBackGesture', event(0));
  for (final p in [0.2, 0.5, 0.8]) {
    await send('updateBackGestureProgress', event(p));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await send(cancel ? 'cancelBackGesture' : 'commitBackGesture');
  await tester.pumpAndSettle();
}

Finder _posterOf(String title) => find.descendant(
      of: find.widgetWithText(AnimeCard, title),
      matching: find.byType(AnimePoster),
    );

void main() {
  testWidgets('the poster comes back after a back swipe from the detail page',
      (tester) async {
    setScreenSize(tester, 400);
    await pumpApp(
      tester,
      animeRepository: FakeAnimeRepository()
        ..nextFeed = [anime(1, title: 'Frieren'), anime(2, title: 'Dandadan')],
    );
    expect(_posterOf('Frieren'), findsOneWidget);

    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailScreen), findsOneWidget);

    await _backSwipe(tester);

    expect(find.byType(DetailScreen), findsNothing);
    // The bug: the poster stayed hidden (the Hero kept its empty placeholder).
    expect(_posterOf('Frieren'), findsOneWidget);
    expect(_posterOf('Dandadan'), findsOneWidget);
  });

  testWidgets('a cancelled back swipe stays on the detail page',
      (tester) async {
    setScreenSize(tester, 400);
    await pumpApp(
      tester,
      animeRepository: FakeAnimeRepository()
        ..nextFeed = [anime(1, title: 'Frieren')],
    );
    await tester.tap(find.text('Frieren'));
    await tester.pumpAndSettle();

    await _backSwipe(tester, cancel: true);

    expect(find.byType(DetailScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(DetailScreen),
        matching: find.byType(AnimePoster),
      ),
      findsOneWidget,
    );

    // A real back afterwards still brings the list poster back.
    await _backSwipe(tester);
    expect(_posterOf('Frieren'), findsOneWidget);
  });

  testWidgets('the My List poster comes back after a back swipe',
      (tester) async {
    setScreenSize(tester, 400);
    await pumpApp(
      tester,
      animeRepository:
          FakeAnimeRepository(cached: [anime(1, title: 'Frieren')]),
      entriesRepository: FakeEntriesRepository(
        entries: const [ListEntry(animeId: 1, status: WatchStatus.watching)],
        anime: [anime(1, title: 'Frieren')],
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('My List'),
      ),
    );
    await tester.pumpAndSettle();
    final row = find.widgetWithText(ListTile, 'Frieren');
    Finder rowPoster() =>
        find.descendant(of: row, matching: find.byType(AnimePoster));
    expect(rowPoster(), findsOneWidget);

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(DetailScreen), findsOneWidget);

    await _backSwipe(tester);

    expect(find.byType(DetailScreen), findsNothing);
    expect(rowPoster(), findsOneWidget);
  });
}
