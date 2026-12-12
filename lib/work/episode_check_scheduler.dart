import 'package:workmanager/workmanager.dart';

/// Names WorkManager uses to identify our work.
const String episodeCheckTask = 'episode_check';
const String episodeCheckUniqueName = 'episode_check_periodic';
const String episodeCheckNowUniqueName = 'episode_check_now';

/// Turns the two Settings switches into WorkManager jobs.
///
/// The UI talks to this class, never to `Workmanager` directly, so tests can
/// replace it with a fake that just records the calls.
class EpisodeCheckScheduler {
  EpisodeCheckScheduler([Workmanager? workmanager])
      : _workmanager = workmanager ?? Workmanager();

  final Workmanager _workmanager;

  /// How often Android runs the periodic check (15 minutes is the minimum
  /// WorkManager allows; a few hours is plenty for new episodes).
  static const frequency = Duration(hours: 6);

  /// Wi-Fi only maps to an *unmetered* network; otherwise any connection.
  static NetworkType networkTypeFor({required bool wifiOnly}) =>
      wifiOnly ? NetworkType.unmetered : NetworkType.connected;

  /// Called on startup and whenever either switch changes.
  /// Registering again with [ExistingPeriodicWorkPolicy.update] keeps the
  /// schedule but applies the new network constraint.
  Future<void> apply({
    required bool notificationsEnabled,
    required bool wifiOnly,
  }) async {
    if (!notificationsEnabled) {
      await _workmanager.cancelByUniqueName(episodeCheckUniqueName);
      return;
    }
    await _workmanager.registerPeriodicTask(
      episodeCheckUniqueName,
      episodeCheckTask,
      frequency: frequency,
      constraints: Constraints(networkType: networkTypeFor(wifiOnly: wifiOnly)),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 1),
    );
  }

  /// "Check now" in Settings: a one-off run of the same task.
  Future<void> checkNow({required bool wifiOnly}) {
    return _workmanager.registerOneOffTask(
      episodeCheckNowUniqueName,
      episodeCheckTask,
      constraints: Constraints(networkType: networkTypeFor(wifiOnly: wifiOnly)),
      existingWorkPolicy: ExistingWorkPolicy.replace,
    );
  }
}
