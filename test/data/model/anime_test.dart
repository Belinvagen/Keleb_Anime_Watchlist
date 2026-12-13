import 'package:anime_watchlist/data/model/anime.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('displayTitle prefers the English title', () {
    expect(
      const Anime(id: 1, title: 'Sousou no Frieren', titleEnglish: 'Frieren')
          .displayTitle,
      'Frieren',
    );
  });

  test('displayTitle falls back to the original title when English is empty',
      () {
    expect(const Anime(id: 1, title: 'Dandadan').displayTitle, 'Dandadan');
    expect(
      const Anime(id: 1, title: 'Dandadan', titleEnglish: '').displayTitle,
      'Dandadan',
    );
  });

  test('two anime with the same fields are equal (value equality)', () {
    const a = Anime(id: 1, title: 'A', episodes: 12, score: 8.5);
    const b = Anime(id: 1, title: 'A', episodes: 12, score: 8.5);
    const c = Anime(id: 1, title: 'A', episodes: 13, score: 8.5);

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(c));
  });
}
