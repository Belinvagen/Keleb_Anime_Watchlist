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
import 'search_notifier.dart';

/// Currently airing anime, plus a search field on top. With text in the
/// field the screen shows search results instead of the feed.
///
/// Only renders [DiscoverState] / [SearchState] and forwards events to
/// [DiscoverNotifier] / [SearchNotifier].
class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(discoverProvider);
    final searching = ref.watch(searchProvider.select((s) => s.isActive));
    final searchLoading = ref.watch(searchProvider.select((s) => s.isLoading));

    final showProgress = searching
        ? searchLoading
        : feed.isRefreshing && feed.offlineMessage == null;

    return ActiveTabHeroMode(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Discover'),
          bottom: showProgress
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(4),
                  child: LinearProgressIndicator(),
                )
              : null,
        ),
        body: Column(
          children: [
            const _SearchField(),
            Expanded(
              child: searching ? const _SearchResults() : const _Feed(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the detail page; the anime goes along as `extra` so the page can
/// draw at once and the Hero has a target.
void _openDetail(BuildContext context, Anime anime) =>
    context.push(AppRoutes.anime(anime.id), extra: anime);

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  // Starts from the notifier's text, so it survives the widget being rebuilt.
  late final _controller =
      TextEditingController(text: ref.read(searchProvider).query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(searchProvider.notifier);
    final hasText = ref.watch(searchProvider.select((s) => s.query.isNotEmpty));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SearchBar(
        controller: _controller,
        hintText: 'Search anime',
        leading: const Icon(Icons.search),
        textInputAction: TextInputAction.search,
        elevation: const WidgetStatePropertyAll(0),
        onChanged: notifier.setQuery,
        trailing: [
          if (hasText)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Clear search',
              onPressed: () {
                _controller.clear();
                notifier.clear();
              },
            ),
        ],
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);

    final (emptyTitle, emptyMessage) = state.isTooShort
        ? (
            'Keep typing',
            'Type at least ${SearchNotifier.minLength} characters.'
          )
        : ('No results', 'Nothing matches "${state.resultsQuery}".');

    return Column(
      children: [
        // A failed request with older results still on screen.
        if (state.error != null && state.results != null)
          OfflineBanner(
            message: state.error!,
            prefix: 'Showing earlier results.',
            onRetry: notifier.retry,
          ),
        Expanded(
          child: AsyncStateView<List<Anime>>(
            state: state.view,
            onRetry: notifier.retry,
            emptyIcon: state.isTooShort ? Icons.keyboard : Icons.search_off,
            emptyTitle: emptyTitle,
            emptyMessage: emptyMessage,
            dataBuilder: (context, results) => ListView.builder(
              key: const PageStorageKey('search-results'),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: results.length,
              itemBuilder: (context, index) {
                final anime = results[index];
                return AnimeCard(
                  key: ValueKey(anime.id),
                  anime: anime,
                  heroTag: posterHeroTag(anime.id),
                  onTap: () => _openDetail(context, anime),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Feed extends ConsumerWidget {
  const _Feed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoverProvider);
    final notifier = ref.read(discoverProvider.notifier);

    return Column(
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
                padding: const EdgeInsets.only(bottom: 8),
                itemCount: feed.length,
                itemBuilder: (context, index) {
                  final anime = feed[index];
                  return AnimeCard(
                    key: ValueKey(anime.id),
                    anime: anime,
                    heroTag: posterHeroTag(anime.id),
                    onTap: () => _openDetail(context, anime),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
