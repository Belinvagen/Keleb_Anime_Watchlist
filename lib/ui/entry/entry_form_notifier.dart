import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/model/anime.dart';
import '../../data/model/list_entry.dart';
import '../../data/model/watch_status.dart';
import '../../data/remote/app_exception.dart';
import '../../di/providers.dart';
import '../common/ui_state.dart';

/// Everything the entry form draws. The widget keeps no values of its own:
/// text fields send every change here and show [episodesError].
class EntryFormState {
  const EntryFormState({
    required this.anime,
    this.isEditing = false,
    this.status = WatchStatus.planned,
    this.episodesText = '0',
    this.rating,
    this.notes = '',
    this.episodesError,
    this.isSaving = false,
  });

  /// The anime being added; loading until it is read from the database.
  final UiState<Anime> anime;

  /// True when the anime was already on the list (form prefilled).
  final bool isEditing;
  final WatchStatus status;

  /// Raw text of the episodes field, validated on change and on save.
  final String episodesText;

  /// 1-10, or null for "no rating".
  final int? rating;
  final String notes;
  final String? episodesError;
  final bool isSaving;

  /// Total episodes when known, used for the upper limit.
  int? get totalEpisodes => switch (anime) {
        UiData(:final value) => value.episodes,
        _ => null,
      };

  bool get canSave =>
      anime is UiData<Anime> && episodesError == null && !isSaving;

  EntryFormState copyWith({
    UiState<Anime>? anime,
    bool? isEditing,
    WatchStatus? status,
    String? episodesText,
    int? Function()? rating,
    String? notes,
    String? Function()? episodesError,
    bool? isSaving,
  }) {
    return EntryFormState(
      anime: anime ?? this.anime,
      isEditing: isEditing ?? this.isEditing,
      status: status ?? this.status,
      episodesText: episodesText ?? this.episodesText,
      rating: rating != null ? rating() : this.rating,
      notes: notes ?? this.notes,
      episodesError:
          episodesError != null ? episodesError() : this.episodesError,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

/// Result of [EntryFormNotifier.save], so the screen knows whether to close.
sealed class SaveResult {
  const SaveResult();
}

final class Saved extends SaveResult {
  const Saved({required this.wasNew});

  /// True when the anime was added, false when an entry was updated.
  final bool wasNew;
}

final class SaveFailed extends SaveResult {
  const SaveFailed([this.message]);

  /// Null when the form is invalid (errors are shown next to the fields).
  final String? message;
}

/// State holder for the add/edit form of one anime (`/entry/:animeId`).
/// Owns the form values and the validation rules.
class EntryFormNotifier extends AutoDisposeFamilyNotifier<EntryFormState, int> {
  bool _alive = true;

  @override
  EntryFormState build(int animeId) {
    ref.onDispose(() => _alive = false);
    unawaited(_load());
    return const EntryFormState(anime: UiLoading());
  }

  /// Reads the anime and any existing entry once, and prefills the form.
  /// If the anime is not cached (e.g. opened from a link), fetches it.
  Future<void> _load() async {
    final animeRepository = ref.read(animeRepositoryProvider);
    final entriesRepository = ref.read(entriesRepositoryProvider);
    try {
      var anime = await animeRepository.watchAnime(arg).first;
      if (anime == null) {
        await animeRepository.refreshAnime(arg);
        anime = await animeRepository.watchAnime(arg).first;
      }
      final entry = await entriesRepository.watchEntry(arg).first;
      if (!_alive) return;

      if (anime == null) {
        state = state.copyWith(anime: const UiEmpty());
        return;
      }
      state = entry == null
          ? EntryFormState(anime: UiData(anime))
          : EntryFormState(
              anime: UiData(anime),
              isEditing: true,
              status: entry.status,
              episodesText: '${entry.episodesWatched}',
              rating: entry.rating,
              notes: entry.notes ?? '',
            );
    } on AppException catch (e) {
      if (_alive) state = state.copyWith(anime: UiError(e.message));
    } catch (_) {
      if (_alive) {
        state = state.copyWith(
          anime: const UiError('Unexpected error. Please try again.'),
        );
      }
    }
  }

  /// Retry after a failed load.
  Future<void> retry() {
    state = state.copyWith(anime: const UiLoading());
    return _load();
  }

  void setStatus(WatchStatus status) {
    var next = state.copyWith(status: status);
    // Marking as completed fills in all episodes when the total is known.
    final total = state.totalEpisodes;
    if (status == WatchStatus.completed && total != null) {
      next = next.copyWith(episodesText: '$total', episodesError: () => null);
    }
    state = next;
  }

  void setEpisodes(String text) {
    state = state.copyWith(
      episodesText: text,
      episodesError: () => validateEpisodes(text, state.totalEpisodes),
    );
  }

  /// The − and + buttons next to the field.
  void stepEpisodes(int delta) {
    final current = int.tryParse(state.episodesText.trim()) ?? 0;
    final total = state.totalEpisodes;
    var next = current + delta;
    if (next < 0) next = 0;
    if (total != null && next > total) next = total;
    setEpisodes('$next');
  }

  void setRating(int? rating) => state = state.copyWith(rating: () => rating);

  void setNotes(String notes) => state = state.copyWith(notes: notes);

  /// Validates and writes the entry. Never throws.
  Future<SaveResult> save() async {
    final current = state;
    final anime = current.anime;
    if (anime is! UiData<Anime> || current.isSaving) {
      return const SaveFailed();
    }

    final error = validateEpisodes(current.episodesText, anime.value.episodes);
    if (error != null) {
      state = current.copyWith(episodesError: () => error);
      return const SaveFailed();
    }

    state = current.copyWith(isSaving: true);
    try {
      final notes = current.notes.trim();
      await ref.read(entriesRepositoryProvider).save(
            ListEntry(
              animeId: arg,
              status: current.status,
              episodesWatched: int.parse(current.episodesText.trim()),
              rating: current.rating,
              notes: notes.isEmpty ? null : notes,
            ),
          );
      return Saved(wasNew: !current.isEditing);
    } catch (_) {
      return const SaveFailed('Could not save. Please try again.');
    } finally {
      if (_alive) state = state.copyWith(isSaving: false);
    }
  }

  /// Removes the anime from the list (edit mode only).
  Future<void> delete() => ref.read(entriesRepositoryProvider).delete(arg);
}

/// Returns an error message, or null when [text] is a valid episode count:
/// a whole number from 0 to [total] (no upper limit when [total] is null).
String? validateEpisodes(String text, int? total) {
  final value = int.tryParse(text.trim());
  if (value == null) return 'Enter a whole number';
  if (value < 0) return 'Cannot be negative';
  if (total != null && value > total) {
    return 'This anime has only $total episodes';
  }
  return null;
}

final entryFormProvider = NotifierProvider.autoDispose
    .family<EntryFormNotifier, EntryFormState, int>(EntryFormNotifier.new);
