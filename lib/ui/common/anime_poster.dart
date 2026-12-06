import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Poster image with a placeholder while loading, a fallback icon when the
/// URL is missing or broken, and a screen-reader label.
///
/// Images are cached on disk by `cached_network_image`, so posters seen once
/// still show in airplane mode.
class AnimePoster extends StatelessWidget {
  const AnimePoster({
    super.key,
    required this.imageUrl,
    required this.title,
    this.width = 80,
    this.height = 112,
  });

  final String? imageUrl;

  /// Used for the semantic label ("Poster of ...").
  final String title;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final image = (url == null || url.isEmpty)
        ? const _Fallback(icon: Icons.movie_outlined)
        : CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            placeholder: (_, __) => const _Fallback(),
            errorWidget: (_, __, ___) =>
                const _Fallback(icon: Icons.broken_image_outlined),
          );

    return Semantics(
      image: true,
      label: 'Poster of $title',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(width: width, height: height, child: image),
        ),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({this.icon});

  /// Null while loading (shows an empty tinted box).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: icon == null
          ? null
          : Center(child: Icon(icon, color: colors.onSurfaceVariant)),
    );
  }
}
