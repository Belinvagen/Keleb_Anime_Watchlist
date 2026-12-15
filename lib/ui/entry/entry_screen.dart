import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/model/anime.dart';
import '../../data/model/watch_status.dart';
import '../common/anime_poster.dart';
import '../common/async_state_view.dart';
import 'entry_form_notifier.dart';

/// Add/edit form for one anime's list entry (`/entry/:animeId`).
///
/// Only draws [EntryFormState] and forwards every change to
/// [EntryFormNotifier]; validation lives in the notifier.
class EntryScreen extends ConsumerStatefulWidget {
  const EntryScreen({super.key, required this.animeId});

  final int animeId;

  @override
  ConsumerState<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends ConsumerState<EntryScreen> {
  // Text controllers only mirror the notifier's values; they are needed
  // because a TextField keeps the cursor position.
  final _episodes = TextEditingController();
  final _notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = ref.read(entryFormProvider(widget.animeId));
    _episodes.text = state.episodesText;
    _notes.text = state.notes;
  }

  @override
  void dispose() {
    _episodes.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// Copies a value from the notifier into a field when it changed there
  /// (prefill after loading, the − / + buttons, "Completed").
  void _sync(TextEditingController controller, String value) {
    if (controller.text == value) return;
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  Future<void> _save() async {
    final notifier = ref.read(entryFormProvider(widget.animeId).notifier);
    final status = ref.read(entryFormProvider(widget.animeId)).status;
    final messenger = ScaffoldMessenger.of(context);
    final result = await notifier.save();
    if (!mounted) return;

    switch (result) {
      case Saved(:final wasNew):
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              wasNew ? 'Added to ${status.label}' : 'Entry updated',
            ),
          ),
        );
        context.pop();
      case SaveFailed(:final message?):
        messenger.showSnackBar(SnackBar(content: Text(message)));
      case SaveFailed():
        break; // Field errors are already shown.
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove from your list?'),
        content: const Text('Your progress, rating and notes will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    await ref.read(entryFormProvider(widget.animeId).notifier).delete();
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Removed from your list')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = entryFormProvider(widget.animeId);
    ref.listen(provider, (_, next) {
      _sync(_episodes, next.episodesText);
      _sync(_notes, next.notes);
    });
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(state.isEditing ? 'Edit entry' : 'Add to list'),
        actions: [
          if (state.isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remove from list',
              onPressed: _delete,
            ),
        ],
      ),
      body: AsyncStateView<Anime>(
        state: state.anime,
        onRetry: notifier.retry,
        emptyIcon: Icons.search_off,
        emptyTitle: 'Anime not found',
        dataBuilder: (context, anime) => _Form(
          anime: anime,
          state: state,
          notifier: notifier,
          episodes: _episodes,
          notes: _notes,
          onSave: _save,
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({
    required this.anime,
    required this.state,
    required this.notifier,
    required this.episodes,
    required this.notes,
    required this.onSave,
  });

  final Anime anime;
  final EntryFormState state;
  final EntryFormNotifier notifier;
  final TextEditingController episodes;
  final TextEditingController notes;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = anime.episodes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            AnimePoster(
              imageUrl: anime.imageUrl,
              title: anime.displayTitle,
              width: 56,
              height: 78,
            ),
            const SizedBox(width: 16),
            Expanded(
              child:
                  Text(anime.displayTitle, style: theme.textTheme.titleLarge),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Status', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<WatchStatus>(
          segments: [
            for (final status in WatchStatus.values)
              ButtonSegment(value: status, label: Text(status.label)),
          ],
          selected: {state.status},
          // The filled background already marks the choice; a check mark
          // would make "Watching" wrap onto two lines on a phone.
          showSelectedIcon: false,
          onSelectionChanged: (selected) => notifier.setStatus(selected.first),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: IconButton.outlined(
                icon: const Icon(Icons.remove),
                tooltip: 'One episode less',
                onPressed: () => notifier.stepEpisodes(-1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                key: const Key('episodes-field'),
                controller: episodes,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Episodes watched',
                  helperText:
                      total == null ? 'Total not known yet' : '0 to $total',
                  errorText: state.episodesError,
                  border: const OutlineInputBorder(),
                ),
                onChanged: notifier.setEpisodes,
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: IconButton.outlined(
                icon: const Icon(Icons.add),
                tooltip: 'One more episode',
                onPressed: () => notifier.stepEpisodes(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        DropdownButtonFormField<int?>(
          key: const Key('rating-field'),
          // The form is only built after loading, so the prefilled rating is
          // already known here.
          initialValue: state.rating,
          decoration: const InputDecoration(
            labelText: 'Your rating',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('No rating')),
            for (var r = 10; r >= 1; r--)
              DropdownMenuItem(value: r, child: Text('$r / 10')),
          ],
          onChanged: notifier.setRating,
        ),
        const SizedBox(height: 24),
        TextField(
          key: const Key('notes-field'),
          controller: notes,
          minLines: 3,
          maxLines: 6,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Notes (optional)',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
          onChanged: notifier.setNotes,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: state.canSave ? onSave : null,
          icon: state.isSaving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check),
          label: Text(state.isEditing ? 'Save changes' : 'Add to list'),
        ),
      ],
    );
  }
}
