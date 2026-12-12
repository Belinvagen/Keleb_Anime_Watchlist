import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The anime shown in the right-hand pane of Discover on wide screens
/// (600 dp or more), or null when nothing is selected yet.
///
/// Not auto-disposed, so the selection survives switching tabs and
/// rotating the device.
class SelectedAnimeNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int id) => state = id;

  void clear() => state = null;
}

final selectedAnimeIdProvider =
    NotifierProvider<SelectedAnimeNotifier, int?>(SelectedAnimeNotifier.new);
