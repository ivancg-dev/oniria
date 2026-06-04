import 'package:flutter_test/flutter_test.dart';
import 'package:oniria_app/core/models/entry.dart';
import 'package:oniria_app/core/models/entry_statistics.dart';

void main() {
  test('Entry parses a complete API response into typed fields', () {
    final entry = Entry.fromJson({
      'id': 7,
      'title': 'Moonlight',
      'text': 'A quiet dream',
      'imageUrl': '/api/images/abc',
      'isFavorite': true,
      'wordCount': 3,
      'createdAt': '2026-06-03T10:00:00Z',
      'genre': {'id': 2, 'name': 'Tale'},
      'tags': [
        {'id': 4, 'name': 'night'},
      ],
    });

    expect(entry.id, 7);
    expect(entry.genre.name, 'Tale');
    expect(entry.tags.single.name, 'night');
    expect(entry.isFavorite, isTrue);
    expect(entry.createdAt, DateTime.utc(2026, 6, 3, 10));
  });

  test('Entry accepts legacy string tags', () {
    final entry = Entry.fromJson({
      'id': 8,
      'title': 'Moonlight',
      'text': 'A quiet dream',
      'genre': {'id': 2, 'name': 'Tale'},
      'tags': ['night'],
    });

    expect(entry.tags.single.name, 'night');
  });

  test('Entry rejects an invalid nested genre response', () {
    expect(
      () => Entry.fromJson({
        'id': 7,
        'title': 'Moonlight',
        'text': 'A quiet dream',
        'genre': null,
        'tags': <Object>[],
      }),
      throwsA(isA<FormatException>()),
    );
  });

  test('EntryStatistics parses dynamic genre counts', () {
    final stats = EntryStatistics.fromJson({
      'totalEntries': 2,
      'totalWords': 10,
      'favoriteEntries': 1,
      'poetryEntries': 0,
      'taleEntries': 0,
      'thoughtEntries': 0,
      'entriesByGenre': {'Essay': 2},
      'currentStreakDays': 3,
      'maxStreakDays': 5,
      'mostActiveWeekday': 'MONDAY',
      'wordsThisWeek': 120,
      'wordsThisMonth': 400,
      'averageWordsPerWeek': 60.5,
      'averageWordsPerMonth': 200,
      'mostUsedGenreInPeriod': 'Essay',
    });

    expect(stats.entriesByGenre, {'Essay': 2});
    expect(stats.currentStreakDays, 3);
    expect(stats.maxStreakDays, 5);
    expect(stats.mostActiveWeekday, 'MONDAY');
    expect(stats.averageWordsPerWeek, 60.5);
    expect(stats.mostUsedGenreInPeriod, 'Essay');
  });
}
