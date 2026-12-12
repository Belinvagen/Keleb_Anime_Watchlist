import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'app.dart';
import 'data/repository/settings_repository.dart';
import 'di/providers.dart';
import 'work/callback_dispatcher.dart';
import 'work/episode_check_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await _startBackgroundWork(SettingsRepository(prefs));

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const AnimeWatchlistApp(),
    ),
  );
}

/// Tells WorkManager which function to run in the background, then makes
/// sure the periodic check matches the saved switches (on startup the
/// switches may have been changed while a job from an older version exists).
Future<void> _startBackgroundWork(SettingsRepository settings) async {
  if (kIsWeb || !Platform.isAndroid) return;
  try {
    await Workmanager().initialize(callbackDispatcher);
    await EpisodeCheckScheduler().apply(
      notificationsEnabled: settings.notificationsEnabled,
      wifiOnly: settings.wifiOnlySync,
    );
  } catch (e) {
    // The app works without background checks; never block startup.
    debugPrint('Could not start background work: $e');
  }
}
