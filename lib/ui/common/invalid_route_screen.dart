import 'package:flutter/material.dart';

/// Shown when a route argument cannot be parsed, for example `/anime/abc`.
class InvalidRouteScreen extends StatelessWidget {
  const InvalidRouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: const Center(child: Text('This page does not exist.')),
    );
  }
}
