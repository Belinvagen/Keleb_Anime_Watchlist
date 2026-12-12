import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/anime.dart';
import '../common/anime_card.dart';
import '../common/ui_state.dart';
import 'anime_detail_view.dart';
import 'detail_notifier.dart';

/// Detail page for one anime. [animeId] comes from the route `/anime/:id`.
///
/// [preview] is the anime the user tapped (passed as go_router `extra`).
/// It is drawn while the database is still being read, so the page never
/// starts with a spinner and the poster [Hero] has somewhere to land.
/// Deep links have no preview and just show the spinner briefly.
///
/// The content itself is [AnimeDetailView], shared with the two-pane
/// Discover layout; this page only adds the app bar.
class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.animeId, this.preview});

  final int animeId;
  final Anime? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(detailProvider(animeId));
    final shown = shownAnime(state, animeId, preview);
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
      body: AnimeDetailView(
        animeId: animeId,
        preview: preview,
        heroTag: posterHeroTag(animeId),
      ),
    );
  }
}
