import 'package:flutter/material.dart';

import '../../data/model/anime.dart';
import 'anime_poster.dart';

/// One row in an anime list: poster, title, a short info line and the score.
class AnimeCard extends StatelessWidget {
  const AnimeCard({super.key, required this.anime, required this.onTap});

  final Anime anime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final info = [
      if (anime.type != null) anime.type!,
      if (anime.episodes != null) '${anime.episodes} eps',
      if (anime.year != null) '${anime.year}',
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimePoster(imageUrl: anime.imageUrl, title: anime.displayTitle),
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
    );
  }
}
