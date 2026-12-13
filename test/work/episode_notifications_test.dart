import 'package:anime_watchlist/work/episode_changes.dart';
import 'package:anime_watchlist/work/episode_notifications.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPlugin extends Mock implements FlutterLocalNotificationsPlugin {}

class _MockAndroid extends Mock
    implements AndroidFlutterLocalNotificationsPlugin {}

void main() {
  late _MockPlugin plugin;
  late _MockAndroid android;
  late EpisodeNotifications notifications;

  setUpAll(() {
    registerFallbackValue(const InitializationSettings());
    registerFallbackValue(const NotificationDetails());
  });

  setUp(() {
    plugin = _MockPlugin();
    android = _MockAndroid();
    notifications = EpisodeNotifications(plugin);
    when(() => plugin.initialize(settings: any(named: 'settings')))
        .thenAnswer((_) async => true);
    when(() => plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()).thenReturn(android);
    when(
      () => plugin.show(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        notificationDetails: any(named: 'notificationDetails'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async {});
  });

  test('permission granted / denied / unknown', () async {
    when(() => android.requestNotificationsPermission())
        .thenAnswer((_) async => true);
    expect(await notifications.requestPermission(), isTrue);

    when(() => android.requestNotificationsPermission())
        .thenAnswer((_) async => false);
    expect(await notifications.requestPermission(), isFalse);

    // null = the platform could not tell: treat as not allowed.
    when(() => android.requestNotificationsPermission())
        .thenAnswer((_) async => null);
    expect(await notifications.requestPermission(), isFalse);

    // The plugin is initialized only once.
    verify(() => plugin.initialize(settings: any(named: 'settings')))
        .called(1);
  });

  test('show posts one notification per anime on the episode channel',
      () async {
    const change = EpisodeChange(
      animeId: 52991,
      title: 'Frieren',
      oldEpisodes: 12,
      newEpisodes: 13,
      oldStatus: 'Currently Airing',
      newStatus: 'Currently Airing',
    );

    await notifications.show(change);

    final captured = verify(
      () => plugin.show(
        id: 52991,
        title: 'Frieren',
        body: '12 → 13 episodes',
        notificationDetails: captureAny(named: 'notificationDetails'),
        payload: '52991',
      ),
    ).captured;
    final details = captured.single as NotificationDetails;
    expect(details.android!.channelId, EpisodeNotifications.channelId);
  });
}
