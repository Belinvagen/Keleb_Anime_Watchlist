import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/model/anime.dart';
import '../common/anime_card.dart';
import '../common/async_state_view.dart';
import '../navigation/app_router.dart';
import 'discover_notifier.dart';

/// Currently airing anime. Only renders [DiscoverState] and forwards taps
/// and refreshes to [DiscoverNotifier].
class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoverProvider);
    final notifier = ref.read(discoverProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        bottom: state.isRefreshing && state.offlineMessage == null
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: Column(
        children: [
          if (state.offlineMessage != null)
            _OfflineBanner(
              message: state.offlineMessage!,
              onRetry: notifier.refresh,
            ),
          Expanded(
            child: AsyncStateView<List<Anime>>(
              state: state.feed,
              onRetry: notifier.refresh,
              emptyIcon: Icons.tv_off_outlined,
              emptyTitle: 'No anime airing right now',
              emptyMessage: 'Pull down to check again.',
              dataBuilder: (context, feed) => RefreshIndicator(
                onRefresh: notifier.refresh,
                child: ListView.builder(
                  // Keeps the scroll position when switching tabs or rotating.
                  key: const PageStorageKey('discover-list'),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: feed.length,
                  itemBuilder: (context, index) {
                    final anime = feed[index];
                    return AnimeCard(
                      key: ValueKey(anime.id),
                      anime: anime,
                      onTap: () => context.push(AppRoutes.anime(anime.id)),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small strip shown above cached data when the last refresh failed.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.secondaryContainer,
      child: Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(
            children: [
              Icon(Icons.cloud_off, color: colors.onSecondaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Showing saved data. $message',
                  style: TextStyle(color: colors.onSecondaryContainer),
                ),
              ),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      ),
    );
  }
}
