import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ui/discover/discover_notifier.dart';
import 'ui/navigation/app_router.dart';
import 'ui/theme/app_theme.dart';
import 'ui/theme/theme_mode_notifier.dart';

/// Root widget: theme, router and app lifecycle handling.
class AnimeWatchlistApp extends ConsumerStatefulWidget {
  const AnimeWatchlistApp({super.key});

  @override
  ConsumerState<AnimeWatchlistApp> createState() => _AnimeWatchlistAppState();
}

class _AnimeWatchlistAppState extends ConsumerState<AnimeWatchlistApp> {
  /// Tells us when the app goes to the background and comes back.
  /// Created here and disposed in [dispose], so it lives as long as the app.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  /// Back in the foreground: refresh Discover if its data is more than
  /// 5 minutes old. The database keeps everything else up to date.
  void _onResume() {
    ref.read(discoverProvider.notifier).refreshIfStale();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Anime Watchlist',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
