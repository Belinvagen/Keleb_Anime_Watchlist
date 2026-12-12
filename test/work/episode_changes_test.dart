import 'package:anime_watchlist/data/model/anime.dart';
import 'package:anime_watchlist/work/episode_changes.dart';
import 'package:flutter_test/flutter_test.dart';

Anime _anime({int? episodes = 12, String? status = 'Currently Airing'}) =>
    Anime(id: 1, title: 'Frieren', episodes: episodes, status: status);

void main() {
  group('detectChanges', () {
    test('reports a changed episode count', () {
      final change = detectChanges(_anime(episodes: 12), _anime(episodes: 13));

      expect(change, isNotNull);
      expect(change!.animeId, 1);
      expect(change.oldEpisodes, 12);
      expect(change.newEpisodes, 13);
      expect(change.episodesChanged, isTrue);
      expect(change.statusChanged, isFalse);
      expect(change.message, '12 → 13 episodes');
    });

    test('returns null for an unchanged row', () {
      expect(detectChanges(_anime(), _anime()), isNull);
    });

    test('reports a status change', () {
      final change = detectChanges(
        _anime(),
        _anime(status: 'Finished Airing'),
      );

      expect(change!.statusChanged, isTrue);
      expect(change.message, 'Now Finished Airing');
    });

    test('combines both changes in one message', () {
      final change = detectChanges(
        _anime(episodes: null),
        _anime(episodes: 28, status: 'Finished Airing'),
      );

      expect(change!.message, '? → 28 episodes · Now Finished Airing');
    });

    test('ignores other fields such as the score', () {
      const old = Anime(id: 1, title: 'A', episodes: 12, score: 8.1);
      const updated = Anime(id: 1, title: 'A', episodes: 12, score: 9.3);

      expect(detectChanges(old, updated), isNull);
    });

    test('no previous row means nothing to compare', () {
      expect(detectChanges(null, _anime()), isNull);
    });
  });
}
