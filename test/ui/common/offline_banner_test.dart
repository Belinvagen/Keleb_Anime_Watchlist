import 'package:anime_watchlist/ui/common/offline_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the prefix and message; Retry calls back',
      (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OfflineBanner(
            message: 'No internet connection.',
            onRetry: () => retries++,
          ),
        ),
      ),
    );

    expect(find.textContaining('Showing saved data.'), findsOneWidget);
    expect(find.textContaining('No internet connection.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('the prefix can be changed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OfflineBanner(
            message: 'Too many requests.',
            prefix: 'Showing earlier results.',
            onRetry: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Showing earlier results.'), findsOneWidget);
    expect(find.textContaining('Showing saved data.'), findsNothing);
  });
}
