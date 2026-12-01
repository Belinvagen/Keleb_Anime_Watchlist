import 'package:flutter_test/flutter_test.dart';

import 'package:anime_watchlist/main.dart';

void main() {
  testWidgets('app starts and shows the title', (tester) async {
    await tester.pumpWidget(const AnimeWatchlistApp());

    expect(find.text('Anime Watchlist'), findsOneWidget);
  });
}
