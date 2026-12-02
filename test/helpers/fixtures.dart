import 'dart:convert';
import 'dart:io';

/// Reads `test/fixtures/<name>` as a JSON map.
Map<String, dynamic> readJsonFixture(String name) {
  final text = File('test/fixtures/$name').readAsStringSync();
  return jsonDecode(text) as Map<String, dynamic>;
}
