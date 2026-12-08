import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/model/anime.dart';
import '../common/active_tab_hero_mode.dart';
import '../common/anime_card.dart';
import '../common/async_state_view.dart';
import '../common/offline_banner.dart';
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

    return ActiveTabHeroMode(
      child: Scaffold(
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
              OfflineBanner(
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
                        heroTag: posterHeroTag(anime.id),
                        // The anime goes along as `extra` so the detail page
                        // can draw at once and the Hero has a target.
                        onTap: () => context.push(
                          AppRoutes.anime(anime.id),
                          extra: anime,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
