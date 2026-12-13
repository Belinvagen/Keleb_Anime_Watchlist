import 'package:anime_watchlist/work/episode_check_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:workmanager/workmanager.dart';

/// `Workmanager` is a plugin class with many methods and a platform channel
/// behind it; a mocktail mock is simpler than a hand-written fake here.
class _MockWorkmanager extends Mock implements Workmanager {}

void main() {
  late _MockWorkmanager workmanager;
  late EpisodeCheckScheduler scheduler;

  setUpAll(() {
    registerFallbackValue(Constraints());
    registerFallbackValue(ExistingPeriodicWorkPolicy.update);
    registerFallbackValue(ExistingWorkPolicy.replace);
    registerFallbackValue(BackoffPolicy.exponential);
  });

  setUp(() {
    workmanager = _MockWorkmanager();
    scheduler = EpisodeCheckScheduler(workmanager);
    when(() => workmanager.cancelByUniqueName(any())).thenAnswer((_) async {});
    when(
      () => workmanager.registerPeriodicTask(
        any(),
        any(),
        frequency: any(named: 'frequency'),
        constraints: any(named: 'constraints'),
        existingWorkPolicy: any(named: 'existingWorkPolicy'),
        backoffPolicy: any(named: 'backoffPolicy'),
        backoffPolicyDelay: any(named: 'backoffPolicyDelay'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => workmanager.registerOneOffTask(
        any(),
        any(),
        constraints: any(named: 'constraints'),
        existingWorkPolicy: any(named: 'existingWorkPolicy'),
      ),
    ).thenAnswer((_) async {});
  });

  test('Wi-Fi only needs an unmetered network, otherwise any connection', () {
    expect(
      EpisodeCheckScheduler.networkTypeFor(wifiOnly: true),
      NetworkType.unmetered,
    );
    expect(
      EpisodeCheckScheduler.networkTypeFor(wifiOnly: false),
      NetworkType.connected,
    );
  });

  test('notifications off cancels the periodic task', () async {
    await scheduler.apply(notificationsEnabled: false, wifiOnly: true);

    verify(() => workmanager.cancelByUniqueName(episodeCheckUniqueName))
        .called(1);
    verifyNever(
      () => workmanager.registerPeriodicTask(any(), any(),
          frequency: any(named: 'frequency')),
    );
  });

  test('notifications on registers it every 6 h on an unmetered network',
      () async {
    await scheduler.apply(notificationsEnabled: true, wifiOnly: true);

    final captured = verify(
      () => workmanager.registerPeriodicTask(
        episodeCheckUniqueName,
        episodeCheckTask,
        frequency: const Duration(hours: 6),
        constraints: captureAny(named: 'constraints'),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: any(named: 'backoffPolicyDelay'),
      ),
    ).captured;
    expect((captured.single as Constraints).networkType, NetworkType.unmetered);
    verifyNever(() => workmanager.cancelByUniqueName(any()));
  });

  test('Check now registers a one-off run of the same task', () async {
    await scheduler.checkNow(wifiOnly: false);

    final captured = verify(
      () => workmanager.registerOneOffTask(
        episodeCheckNowUniqueName,
        episodeCheckTask,
        constraints: captureAny(named: 'constraints'),
        existingWorkPolicy: ExistingWorkPolicy.replace,
      ),
    ).captured;
    expect((captured.single as Constraints).networkType, NetworkType.connected);
  });
}
