import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ui/theme/app_theme.dart';
import 'ui/theme/theme_mode_notifier.dart';

/// Root widget. The navigation shell replaces the placeholder home in part 3.
class AnimeWatchlistApp extends ConsumerWidget {
  const AnimeWatchlistApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Anime Watchlist',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      home: const _HomePlaceholder(),
    );
  }
}

class _HomePlaceholder extends StatelessWidget {
  const _HomePlaceholder();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Anime Watchlist')),
      body: Center(
        child: Text(
          'Material 3 theme ready',
          style: TextStyle(color: colors.primary),
        ),
      ),
    );
  }
}
