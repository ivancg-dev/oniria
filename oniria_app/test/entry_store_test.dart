import 'package:flutter_test/flutter_test.dart';
import 'package:oniria_app/core/models/entry.dart';
import 'package:oniria_app/core/models/entry_statistics.dart';
import 'package:oniria_app/core/models/genre.dart';
import 'package:oniria_app/core/models/paged_result.dart';
import 'package:oniria_app/core/services/api_service.dart';
import 'package:oniria_app/core/state/entry_store.dart';

void main() {
  test('changing the query preserves the selected genre filter', () async {
    final store = EntryStore(apiService: _FakeApiService());

    await store.setFilters(genre: 'Poetry');
    await store.setFilters(query: 'moon');

    expect(store.selectedGenre, 'Poetry');
    expect(store.query, 'moon');
  });

  test('recent entries remain independent from list filters', () async {
    final store = EntryStore(apiService: _FakeApiService());

    await store.loadRecentEntries();
    await store.setFilters(genre: 'Poetry');

    expect(store.entries, isEmpty);
    expect(store.recentEntries.single.title, 'Recent entry');
  });
}

class _FakeApiService extends ApiService {
  _FakeApiService() : super(baseUrl: 'https://api.example/api');

  static const recentEntry = Entry(
    id: 1,
    title: 'Recent entry',
    text: 'A dream',
    genre: Genre(id: 2, name: 'Tale'),
    tags: [],
  );

  @override
  Future<PagedResult<Entry>> getEntries({
    int page = 0,
    int size = 20,
    String? query,
    String? title,
    String? text,
    String? tag,
    String? genre,
    bool? favorite,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    return PagedResult<Entry>(
      content: genre == null && (query == null || query.isEmpty)
          ? const [recentEntry]
          : const [],
      page: page,
      size: size,
      totalElements: 0,
      totalPages: 0,
      isLast: true,
    );
  }

  @override
  Future<EntryStatistics> getStats({
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    return const EntryStatistics(
      totalEntries: 0,
      totalWords: 0,
      poetryEntries: 0,
      taleEntries: 0,
      thoughtEntries: 0,
      favoriteEntries: 0,
      entriesByGenre: {},
    );
  }

  @override
  Future<List<Genre>> getGenres() async => const [];
}
