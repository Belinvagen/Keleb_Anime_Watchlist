import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../navigation/app_router.dart';

/// Placeholder. Replaced by the real feed in part 7.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () => context.push(AppRoutes.anime(1)),
              child: const Text('Open detail (debug)'),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () => context.push(AppRoutes.entry(1)),
              child: const Text('Open entry form (debug)'),
            ),
          ],
        ),
      ),
    );
  }
}
