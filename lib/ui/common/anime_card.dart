import 'package:flutter/material.dart';

import '../../data/model/anime.dart';
import 'anime_poster.dart';

/// One row in an anime list: poster, title, a short info line and the score.
class AnimeCard extends StatelessWidget {
  const AnimeCard({
    super.key,
    required this.anime,
    required this.onTap,
    this.heroTag,
    this.selected = false,
  });

  final Anime anime;
  final VoidCallback onTap;

  /// When set, the poster flies to the detail page with this [Hero] tag.
  /// Optional because a page may show the same anime twice (two Heroes
  /// with one tag is an error), so each list opts in.
  final Object? heroTag;

  /// Highlighted as the anime shown in the detail pane (wide screens).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final info = [
      if (anime.type != null) anime.type!,
      if (anime.episodes case final n?) n == 1 ? '1 ep' : '$n eps',
      if (anime.year != null) '${anime.year}',
    ].join(' · ');

    return Card(
      color: selected ? colors.secondaryContainer : null,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Semantics(
        selected: selected,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _maybeHero(
                  AnimePoster(
                    imageUrl: anime.imageUrl,
                    title: anime.displayTitle,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        anime.displayTitle,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (info.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          info,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (anime.status != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          anime.status!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (anime.score != null) ...[
                        const SizedBox(height: 8),
                        Semantics(
                          label: 'Score ${anime.score!.toStringAsFixed(2)}',
                          child: ExcludeSemantics(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 18,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  anime.score!.toStringAsFixed(2),
                                  style: theme.textTheme.labelLarge,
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
          ),
        ),
      ),
    );
  }

  Widget _maybeHero(Widget child) {
    final tag = heroTag;
    return tag == null ? child : Hero(tag: tag, child: child);
  }
}

/// Hero tag shared by a Discover card's poster and the detail page poster.
String posterHeroTag(int animeId) => 'anime-poster-$animeId';
