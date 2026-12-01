import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ui/navigation/app_router.dart';
import 'ui/theme/app_theme.dart';
import 'ui/theme/theme_mode_notifier.dart';

/// Root widget: theme plus the router.
class AnimeWatchlistApp extends ConsumerWidget {
  const AnimeWatchlistApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Anime Watchlist',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
