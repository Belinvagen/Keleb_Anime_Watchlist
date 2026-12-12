import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'episode_changes.dart';

/// Thin wrapper around `flutter_local_notifications` for episode updates.
/// Used from the UI isolate (permission request) and from the background
/// worker (showing notifications); each isolate creates its own instance.
class EpisodeNotifications {
  EpisodeNotifications([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const channelId = 'episode_updates';
  static const channelName = 'Episode updates';
  static const channelDescription =
      'New episodes and status changes for anime you are watching';

  /// Small white icon in `android/app/src/main/res/drawable`.
  static const androidIcon = 'ic_stat_episode';

  Future<void> init() async {
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(androidIcon),
      ),
    );
    _initialized = true;
  }

  /// Android 13+ asks the user with a system dialog; older versions grant
  /// it at install time. Returns true when notifications may be shown.
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    return await android.requestNotificationsPermission() ?? false;
  }

  /// One notification per anime: a later change replaces the earlier one.
  Future<void> show(EpisodeChange change) async {
    await init();
    await _plugin.show(
      id: change.animeId,
      title: change.title,
      body: change.message,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      payload: '${change.animeId}',
    );
  }
}
