import 'package:flutter/material.dart';

/// Placeholder. Replaced by the add/edit form in part 9.
class EntryScreen extends StatelessWidget {
  const EntryScreen({super.key, required this.animeId});

  final int animeId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entry')),
      body: Center(child: Text('Entry form for anime $animeId')),
    );
  }
}
