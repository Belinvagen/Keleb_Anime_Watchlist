import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../data/local/app_database.dart';
import '../data/remote/dio_factory.dart';
import '../data/remote/kitsu_api.dart';
import '../data/repository/anime_repository.dart';
import '../data/repository/entries_repository.dart';
import '../data/repository/settings_repository.dart';
import 'episode_check.dart';
import 'episode_notifications.dart';

/// Entry point WorkManager calls in a *separate* background isolate.
///
/// That isolate shares no memory with the UI: no Riverpod container, no
/// providers. So it builds its own Dio and database with the same factory
/// functions the app uses (`createKitsuDio`, `AppDatabase.open`).
///
/// `@pragma('vm:entry-point')` stops the compiler from removing this
/// function in release builds, since nothing in Dart code calls it.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();

    // The user may have turned the check off after this run was queued.
    final prefs = await SharedPreferences.getInstance();
    if (!SettingsRepository(prefs).notificationsEnabled) return true;

    final db = AppDatabase.open();
    final dio = createKitsuDio();
    final notifications = EpisodeNotifications();
    try {
      final check = EpisodeCheck(
        anime: AnimeRepository(api: KitsuApi(dio), dao: db.animeDao),
        entries: EntriesRepository(dao: db.entriesDao),
        notify: notifications.show,
      );
      return await check.run();
    } catch (e) {
      debugPrint('Episode check failed: $e');
      return false;
    } finally {
      dio.close();
      await db.close();
    }
  });
}
