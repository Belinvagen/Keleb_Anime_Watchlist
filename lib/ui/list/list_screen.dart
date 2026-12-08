import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/model/list_entry.dart';
import '../../data/model/watch_status.dart';
import '../common/active_tab_hero_mode.dart';
import '../common/anime_card.dart';
import '../common/anime_poster.dart';
import '../common/async_state_view.dart';
import '../navigation/app_router.dart';
import 'shelf_notifier.dart';

/// My List: one tab per [WatchStatus]. Each tab is its own lazy list read
/// from the database, so it updates by itself after a save or delete.
class ListScreen extends StatelessWidget {
  const ListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ActiveTabHeroMode(
      child: DefaultTabController(
        length: WatchStatus.values.length,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('My List'),
            bottom: TabBar(
              tabs: [
                for (final status in WatchStatus.values)
                  Tab(text: status.label),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              for (final status in WatchStatus.values) _Shelf(status: status),
            ],
          ),
        ),
      ),
    );
  }
}

class _Shelf extends ConsumerWidget {
  const _Shelf({required this.status});

  final WatchStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(shelfProvider(status));

    return AsyncStateView<List<EntryWithAnime>>(
      state: state,
      emptyIcon: _emptyIcon(status),
      emptyTitle: 'Nothing in ${status.label} yet',
      emptyMessage: 'Open an anime and tap "Add to list".',
      dataBuilder: (context, items) => ListView.builder(
        // Keeps each tab's scroll position.
        key: PageStorageKey('list-${status.name}'),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Dismissible(
            key: ValueKey('entry-${item.anime.id}'),
            direction: DismissDirection.endToStart,
            background: const _DeleteBackground(),
            onDismissed: (_) => _delete(context, ref, item),
            child: _EntryTile(item: item),
          );
        },
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    EntryWithAnime item,
  ) async {
    final notifier = ref.read(shelfProvider(status).notifier);
    final messenger = ScaffoldMessenger.of(context);
    final removed = await notifier.delete(item);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${item.anime.displayTitle}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => notifier.restore(removed),
          ),
        ),
      );
  }

  static IconData _emptyIcon(WatchStatus status) => switch (status) {
        WatchStatus.watching => Icons.play_circle_outline,
        WatchStatus.planned => Icons.bookmark_border,
        WatchStatus.completed => Icons.check_circle_outline,
      };
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.item});

  final EntryWithAnime item;

  @override
  Widget build(BuildContext context) {
    final entry = item.entry;
    final anime = item.anime;
    final total = anime.episodes;
    final progress = total == null
        ? '${entry.episodesWatched} episodes watched'
        : '${entry.episodesWatched} / $total episodes';
    final subtitle = [
      progress,
      if (entry.rating != null) 'rated ${entry.rating}/10',
    ].join(' · ');

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Hero(
        tag: posterHeroTag(anime.id),
        child: AnimePoster(
          imageUrl: anime.imageUrl,
          title: anime.displayTitle,
          width: 48,
          height: 68,
        ),
      ),
      title: Text(
        anime.displayTitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(subtitle),
      trailing: IconButton(
        icon: const Icon(Icons.edit_outlined),
        tooltip: 'Edit entry for ${anime.displayTitle}',
        onPressed: () => context.push(AppRoutes.entry(anime.id)),
      ),
      onTap: () => context.push(AppRoutes.anime(anime.id), extra: anime),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.errorContainer,
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Icon(
            Icons.delete_outline,
            color: colors.onErrorContainer,
            semanticLabel: 'Delete',
          ),
        ),
      ),
    );
  }
}
