import 'package:anime_watchlist/data/remote/app_exception.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anime_repository.dart';
import '../../helpers/pump_app.dart';

/// Sends the app to the background and brings it back, like pressing Home
/// and reopening it.
Future<void> _backgroundAndResume(WidgetTester tester) async {
  final binding = tester.binding;
  binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('resume refreshes Discover only when data is over 5 minutes old',
      (tester) async {
    var now = DateTime(2026, 12, 10, 12);
    final repository = FakeAnimeRepository()..nextFeed = [anime(1)];

    await pumpApp(tester, animeRepository: repository, clock: () => now);
    expect(repository.refreshCount, 1); // first load

    now = now.add(const Duration(minutes: 2));
    await _backgroundAndResume(tester);
    expect(repository.refreshCount, 1); // still fresh

    now = now.add(const Duration(minutes: 4)); // 6 minutes since the refresh
    await _backgroundAndResume(tester);
    expect(repository.refreshCount, 2);
  });

  testWidgets('resume retries when the last refresh failed', (tester) async {
    final repository = FakeAnimeRepository(cached: [anime(1)])
      ..refreshError = const NetworkException();

    await pumpApp(tester, animeRepository: repository);
    expect(repository.refreshCount, 1);

    repository.refreshError = null;
    await _backgroundAndResume(tester);

    expect(repository.refreshCount, 2);
  });
}
