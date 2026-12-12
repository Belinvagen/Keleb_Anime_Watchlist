import 'package:anime_watchlist/work/episode_changes.dart';
import 'package:anime_watchlist/work/episode_check_scheduler.dart';
import 'package:anime_watchlist/work/episode_notifications.dart';

/// Records what the app asked WorkManager to do, without a platform channel.
class FakeEpisodeCheckScheduler implements EpisodeCheckScheduler {
  /// Every call as text, e.g. `apply(on, wifi)`, `apply(off)`, `checkNow`.
  final List<String> calls = [];

  @override
  Future<void> apply({
    required bool notificationsEnabled,
    required bool wifiOnly,
  }) async {
    calls.add(notificationsEnabled
        ? 'apply(on, ${wifiOnly ? 'wifi' : 'any'})'
        : 'apply(off)');
  }

  @override
  Future<void> checkNow({required bool wifiOnly}) async {
    calls.add('checkNow(${wifiOnly ? 'wifi' : 'any'})');
  }
}

/// Answers the permission request with [permissionGranted] and keeps
/// shown notifications in a list.
class FakeEpisodeNotifications implements EpisodeNotifications {
  FakeEpisodeNotifications({this.permissionGranted = true});

  bool permissionGranted;
  int permissionRequests = 0;
  final List<EpisodeChange> shown = [];

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<void> show(EpisodeChange change) async => shown.add(change);
}
