import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/anime.dart';
import '../../data/remote/app_exception.dart';
import '../../di/providers.dart';
import '../common/ui_state.dart';

/// Everything the search part of Discover draws.
class SearchState {
  const SearchState({
    this.query = '',
    this.results,
    this.resultsQuery,
    this.isLoading = false,
    this.error,
  });

  /// Exactly what is in the text field.
  final String query;

  /// The last results that arrived, kept on screen while the next request
  /// runs. Null before the first answer.
  final List<Anime>? results;

  /// The query [results] belong to.
  final String? resultsQuery;
  final bool isLoading;

  /// Message of the last failed request, shown with a Retry button.
  final String? error;

  /// True while the field has text; Discover then shows search instead of
  /// the feed.
  bool get isActive => query.trim().isNotEmpty;

  /// True when the text is too short to send (1 character).
  bool get isTooShort =>
      isActive && query.trim().length < SearchNotifier.minLength;

  /// What the results area shows, as one of the four UI states.
  UiState<List<Anime>> get view {
    final shown = results;
    if (shown != null) return shown.isEmpty ? const UiEmpty() : UiData(shown);
    if (error != null) return UiError(error!);
    if (isTooShort) return const UiEmpty();
    return const UiLoading(); // waiting for the debounce or the answer
  }

  SearchState copyWith({
    String? query,
    List<Anime>? Function()? results,
    String? Function()? resultsQuery,
    bool? isLoading,
    String? Function()? error,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results != null ? results() : this.results,
      resultsQuery: resultsQuery != null ? resultsQuery() : this.resultsQuery,
      isLoading: isLoading ?? this.isLoading,
      error: error != null ? error() : this.error,
    );
  }
}

/// State holder for the Discover search field.
///
/// * waits [debounce] after the last keystroke before calling the API,
///   so typing "frieren" sends one request, not seven;
/// * ignores queries shorter than [minLength];
/// * keeps the previous results visible while the next request runs;
/// * drops a response whose query is no longer the one in the field.
///
/// Not auto-disposed: the text and results survive tab switches and
/// rotation.
class SearchNotifier extends Notifier<SearchState> {
  static const debounce = Duration(milliseconds: 400);
  static const minLength = 2;

  Timer? _timer;

  @override
  SearchState build() {
    ref.onDispose(() => _timer?.cancel());
    return const SearchState();
  }

  /// Called on every keystroke.
  void setQuery(String text) {
    _timer?.cancel();
    final trimmed = text.trim();

    if (trimmed.isEmpty) {
      // Cleared: back to the feed, forget old results.
      state = SearchState(query: text);
      return;
    }

    state = state.copyWith(query: text);
    if (trimmed.length < minLength) {
      state = state.copyWith(isLoading: false, error: () => null);
      return;
    }
    // Same text as what is already shown (e.g. a trailing space): nothing
    // to fetch. Any request still running is for other text and will be
    // ignored when it answers.
    if (trimmed == state.resultsQuery) {
      state = state.copyWith(isLoading: false, error: () => null);
      return;
    }

    // A new query: an old error no longer applies.
    state = state.copyWith(error: () => null);
    _timer = Timer(debounce, () => _search(trimmed));
  }

  void clear() => setQuery('');

  /// Retry button: searches again straight away.
  Future<void> retry() {
    _timer?.cancel();
    final trimmed = state.query.trim();
    if (trimmed.length < minLength) return Future.value();
    return _search(trimmed);
  }

  Future<void> _search(String query) async {
    state = state.copyWith(isLoading: true, error: () => null);
    try {
      final results = await ref.read(animeRepositoryProvider).search(query);
      if (!_isCurrent(query)) return; // the user typed something else
      state = state.copyWith(
        results: () => results,
        resultsQuery: () => query,
        isLoading: false,
      );
    } on AppException catch (e) {
      if (!_isCurrent(query)) return;
      state = state.copyWith(isLoading: false, error: () => e.message);
    } catch (_) {
      if (!_isCurrent(query)) return;
      state = state.copyWith(
        isLoading: false,
        error: () => 'Unexpected error. Please try again.',
      );
    }
  }

  bool _isCurrent(String query) => state.query.trim() == query;
}

final searchProvider =
    NotifierProvider<SearchNotifier, SearchState>(SearchNotifier.new);
