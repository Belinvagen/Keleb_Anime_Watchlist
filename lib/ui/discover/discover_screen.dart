import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/model/anime.dart';
import '../common/active_tab_hero_mode.dart';
import '../common/anime_card.dart';
import '../common/async_state_view.dart';
import '../common/offline_banner.dart';
import '../detail/anime_detail_view.dart';
import '../navigation/app_router.dart';
import 'discover_notifier.dart';
import 'search_notifier.dart';
import 'selected_anime.dart';

/// Currently airing anime, plus a search field on top. With text in the
/// field the screen shows search results instead of the feed.
///
/// Adaptive: below [twoPaneBreakpoint] wide, tapping a card opens the
/// detail page (`/anime/:id`). At 600 dp or wider (tablets, phones in
/// landscape) the list stays on the left and the selected anime is shown
/// on the right, using [selectedAnimeIdProvider].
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
        body: LayoutBuilder(
          builder: (context, constraints) {
            final twoPane = constraints.maxWidth >= twoPaneBreakpoint;
            final list = Column(
              children: [
                const _SearchField(),
                Expanded(
                  child: searching
                      ? _SearchResults(twoPane: twoPane)
                      : _Feed(twoPane: twoPane),
                ),
              ],
            );
            if (!twoPane) return list;

            return Row(
              children: [
                // The list keeps a comfortable reading width; the detail
                // pane gets the rest.
                SizedBox(width: listPaneWidth, child: list),
                const VerticalDivider(width: 1),
                const Expanded(child: _DetailPane()),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Width (dp) from which Discover shows list and detail side by side.
/// 600 dp is where Material 3 window size classes go from "compact" to
/// "medium".
const double twoPaneBreakpoint = 600;

/// Width of the list in the two-pane layout.
const double listPaneWidth = 360;

/// What tapping a card does. One pane: open the detail page; the anime goes
/// along as `extra` so the page can draw at once and the Hero has a target.
/// Two panes: show it on the right instead.
void _openDetail(
  BuildContext context,
  WidgetRef ref,
  Anime anime, {
  required bool twoPane,
}) {
  if (twoPane) {
    ref.read(selectedAnimeIdProvider.notifier).select(anime.id);
  } else {
    context.push(AppRoutes.anime(anime.id), extra: anime);
  }
}

/// Right-hand pane: the selected anime, or a hint when none is selected.
class _DetailPane extends ConsumerWidget {
  const _DetailPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(selectedAnimeIdProvider);
    if (id == null) {
      final colors = Theme.of(context).colorScheme;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_outlined,
                  size: 48, color: colors.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(
                'Select an anime to see its details',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }
    // A new key per anime resets the pane (scroll position, "Show more").
    // No Hero here: the list card with the same tag is on this page too.
    return AnimeDetailView(
      key: ValueKey('detail-pane-$id'),
      animeId: id,
      showRefreshBar: true,
    );
  }
}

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
  const _SearchResults({required this.twoPane});

  final bool twoPane;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchProvider);
    final notifier = ref.read(searchProvider.notifier);
    final selectedId = twoPane ? ref.watch(selectedAnimeIdProvider) : null;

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
                  selected: anime.id == selectedId,
                  onTap: () =>
                      _openDetail(context, ref, anime, twoPane: twoPane),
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
  const _Feed({required this.twoPane});

  final bool twoPane;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoverProvider);
    final notifier = ref.read(discoverProvider.notifier);
    final selectedId = twoPane ? ref.watch(selectedAnimeIdProvider) : null;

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
                    selected: anime.id == selectedId,
                    onTap: () =>
                        _openDetail(context, ref, anime, twoPane: twoPane),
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
