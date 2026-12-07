import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/model/anime.dart';
import '../../data/model/list_entry.dart';
import '../common/anime_card.dart';
import '../common/anime_poster.dart';
import '../common/async_state_view.dart';
import '../common/offline_banner.dart';
import '../common/ui_state.dart';
import '../navigation/app_router.dart';
import 'detail_notifier.dart';

/// Detail page for one anime. [animeId] comes from the route `/anime/:id`.
///
/// [preview] is the anime the user tapped (passed as go_router `extra`).
/// It is drawn while the database is still being read, so the page never
/// starts with a spinner and the poster [Hero] has somewhere to land.
/// Deep links have no preview and just show the spinner briefly.
class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.animeId, this.preview});

  final int animeId;
  final Anime? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(detailProvider(animeId));
    final notifier = ref.read(detailProvider(animeId).notifier);

    final preview = this.preview;
    final shown = switch (state.anime) {
      UiLoading() when preview != null && preview.id == animeId =>
        UiData(preview),
      final other => other,
    };
    final title = switch (shown) {
      UiData(:final value) => value.displayTitle,
      _ => 'Anime',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        bottom: state.isRefreshing && shown is UiData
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
            child: AsyncStateView<Anime>(
              state: shown,
              onRetry: notifier.refresh,
              emptyIcon: Icons.search_off,
              emptyTitle: 'Anime not found',
              emptyMessage: 'It may have been removed from MyAnimeList.',
              dataBuilder: (context, anime) => RefreshIndicator(
                onRefresh: notifier.refresh,
                child: _DetailBody(anime: anime, entry: state.entry),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.anime, required this.entry});

  final Anime anime;
  final ListEntry? entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final entry = this.entry;
    final onList = entry != null;

    final facts = [
      if (anime.type != null) anime.type!,
      if (anime.episodes != null) '${anime.episodes} episodes',
      if (anime.year != null) '${anime.year}',
    ].join(' · ');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: posterHeroTag(anime.id),
              child: AnimePoster(
                imageUrl: anime.imageUrl,
                title: anime.displayTitle,
                width: 140,
                height: 196,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    anime.displayTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                  if (anime.displayTitle != anime.title) ...[
                    const SizedBox(height: 4),
                    Text(
                      anime.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (facts.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(facts, style: theme.textTheme.bodyMedium),
                  ],
                  if (anime.status != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      anime.status!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (anime.score != null) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      label: 'Score ${anime.score!.toStringAsFixed(2)}'
                          ' out of 10',
                      child: ExcludeSemantics(
                        child: Row(
                          children: [
                            Icon(Icons.star_rounded, color: colors.primary),
                            const SizedBox(width: 4),
                            Text(
                              anime.score!.toStringAsFixed(2),
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (onList) ...[
          _EntrySummary(entry: entry, totalEpisodes: anime.episodes),
          const SizedBox(height: 8),
        ],
        Semantics(
          hint: onList
              ? 'Opens the form to edit your entry for ${anime.displayTitle}'
              : 'Opens the form to add ${anime.displayTitle} to your list',
          child: FilledButton.icon(
            onPressed: () => context.push(AppRoutes.entry(anime.id)),
            icon: Icon(onList ? Icons.edit_outlined : Icons.add),
            label: Text(onList ? 'Edit entry' : 'Add to list'),
          ),
        ),
        const SizedBox(height: 24),
        Text('Synopsis', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        _Synopsis(text: anime.synopsis),
      ],
    );
  }
}

/// "Watching · 3 / 12 episodes · rated 8" line above the button.
class _EntrySummary extends StatelessWidget {
  const _EntrySummary({required this.entry, required this.totalEpisodes});

  final ListEntry entry;
  final int? totalEpisodes;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final progress = totalEpisodes == null
        ? '${entry.episodesWatched} episodes watched'
        : '${entry.episodesWatched} / $totalEpisodes episodes';
    final parts = [
      entry.status.label,
      progress,
      if (entry.rating != null) 'rated ${entry.rating}',
    ];
    return Row(
      children: [
        Icon(Icons.bookmark, size: 18, color: colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'On your list: ${parts.join(' · ')}',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// Synopsis cut to a few lines, with "Show more" to expand it. The height
/// change is animated with [AnimatedSize].
class _Synopsis extends StatefulWidget {
  const _Synopsis({required this.text});

  final String? text;

  @override
  State<_Synopsis> createState() => _SynopsisState();
}

class _SynopsisState extends State<_Synopsis> {
  static const _collapsedLines = 5;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = widget.text;
    if (text == null || text.trim().isEmpty) {
      return Text(
        'No synopsis available.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    final style = theme.textTheme.bodyMedium;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Only offer "Show more" when the text really is longer than the
        // collapsed height.
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: _collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: Text(
                text,
                style: style,
                maxLines: _expanded ? null : _collapsedLines,
                overflow:
                    _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
            ),
            if (overflows)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(_expanded ? 'Show less' : 'Show more'),
              ),
          ],
        );
      },
    );
  }
}
