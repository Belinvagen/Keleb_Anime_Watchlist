import 'package:flutter/material.dart';

/// Placeholder. Replaced by the real detail page in part 8.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.animeId});

  final int animeId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anime detail')),
      body: Center(child: Text('Anime $animeId')),
    );
  }
}
