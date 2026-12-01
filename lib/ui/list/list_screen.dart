import 'package:flutter/material.dart';

/// Placeholder. Replaced by the Watching / Planned / Completed tabs in part 9.
class ListScreen extends StatelessWidget {
  const ListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My List')),
      body: const Center(child: Text('Your list will appear here.')),
    );
  }
}
