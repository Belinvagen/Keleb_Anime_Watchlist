import 'package:flutter/material.dart';

void main() {
  runApp(const AnimeWatchlistApp());
}

/// Temporary placeholder. Replaced by the themed app in part 2.
class AnimeWatchlistApp extends StatelessWidget {
  const AnimeWatchlistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Anime Watchlist',
      home: Scaffold(
        body: Center(child: Text('Anime Watchlist')),
      ),
    );
  }
}
