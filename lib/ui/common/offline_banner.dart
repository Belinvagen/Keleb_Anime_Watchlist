import 'package:flutter/material.dart';

/// Small strip shown above cached data when the last refresh failed.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.message,
    required this.onRetry,
    this.prefix = 'Showing saved data.',
  });

  final String message;
  final VoidCallback onRetry;

  /// Says what is still on screen, e.g. "Showing earlier results.".
  final String prefix;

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
                  '$prefix $message',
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
