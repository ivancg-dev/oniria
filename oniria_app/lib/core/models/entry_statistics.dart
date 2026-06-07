import 'json_utils.dart';

/// Resumen agregado de escritura que alimenta inicio y estadisticas.
class EntryStatistics {
  final int totalEntries;
  final int totalWords;
  final int poetryEntries;
  final int taleEntries;
  final int thoughtEntries;
  final int favoriteEntries;
  final Map<String, int> entriesByGenre;
  final int currentStreakDays;
  final int maxStreakDays;
  final String? mostActiveWeekday;
  final int wordsThisWeek;
  final int wordsThisMonth;
  final double averageWordsPerWeek;
  final double averageWordsPerMonth;
  final String? mostUsedGenreInPeriod;

  const EntryStatistics({
    required this.totalEntries,
    required this.totalWords,
    required this.poetryEntries,
    required this.taleEntries,
    required this.thoughtEntries,
    required this.favoriteEntries,
    required this.entriesByGenre,
    this.currentStreakDays = 0,
    this.maxStreakDays = 0,
    this.mostActiveWeekday,
    this.wordsThisWeek = 0,
    this.wordsThisMonth = 0,
    this.averageWordsPerWeek = 0,
    this.averageWordsPerMonth = 0,
    this.mostUsedGenreInPeriod,
  });

  /// Lee las estadisticas devueltas por la API con valores por defecto seguros.
  factory EntryStatistics.fromJson(Map<String, dynamic> json) {
    final poetryEntries = readInt(json, 'poetryEntries');
    final taleEntries = readInt(json, 'taleEntries');
    final thoughtEntries = readInt(json, 'thoughtEntries');
    final entriesByGenre = _readGenreCounts(json['entriesByGenre']);

    return EntryStatistics(
      totalEntries: readInt(json, 'totalEntries'),
      totalWords: readInt(json, 'totalWords'),
      poetryEntries: poetryEntries,
      taleEntries: taleEntries,
      thoughtEntries: thoughtEntries,
      favoriteEntries: readInt(json, 'favoriteEntries'),
      entriesByGenre: entriesByGenre.isEmpty
          ? {
              'Poetry': poetryEntries,
              'Tale': taleEntries,
              'Thought': thoughtEntries,
            }
          : entriesByGenre,
      currentStreakDays: readInt(json, 'currentStreakDays'),
      maxStreakDays: readInt(json, 'maxStreakDays'),
      mostActiveWeekday: json['mostActiveWeekday'] as String?,
      wordsThisWeek: readInt(json, 'wordsThisWeek'),
      wordsThisMonth: readInt(json, 'wordsThisMonth'),
      averageWordsPerWeek: _readDouble(json, 'averageWordsPerWeek'),
      averageWordsPerMonth: _readDouble(json, 'averageWordsPerMonth'),
      mostUsedGenreInPeriod: json['mostUsedGenreInPeriod'] as String?,
    );
  }

  static double _readDouble(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num) {
      return value.toDouble();
    }

    return 0;
  }

  static Map<String, int> _readGenreCounts(Object? value) {
    if (value == null) {
      return const {};
    }

    final json = expectJsonObject(value, 'entriesByGenre');
    return json.map((name, count) {
      if (count is int) {
        return MapEntry(name, count);
      }
      if (count is num) {
        return MapEntry(name, count.toInt());
      }
      throw FormatException('Expected an integer count for genre "$name".');
    });
  }
}
