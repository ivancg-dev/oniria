import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oniria_app/core/models/entry.dart';
import 'package:oniria_app/core/models/entry_statistics.dart';
import 'package:oniria_app/core/models/genre.dart';
import 'package:oniria_app/core/models/paged_result.dart';
import 'package:oniria_app/core/screens/entry/entries_screen.dart';
import 'package:oniria_app/core/services/api_service.dart';
import 'package:oniria_app/core/state/entry_store.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

void main() {
  testWidgets('advanced filters can be dismissed without applying', (
    tester,
  ) async {
    final store = EntryStore(apiService: _FakeApiService());
    await store.loadGenres();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: EntriesScreen(store: store)),
      ),
    );

    await tester.tap(find.byTooltip('Advanced filters').first);
    await tester.pumpAndSettle();

    expect(find.text('Title contains'), findsOneWidget);

    Navigator.of(tester.element(find.text('Title contains'))).pop();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Title contains'), findsNothing);
  });
}

class _FakeApiService extends ApiService {
  _FakeApiService() : super(baseUrl: 'https://api.example/api');

  @override
  Future<List<Genre>> getGenres() async {
    return const [Genre(id: 1, name: 'Poetry'), Genre(id: 2, name: 'Tale')];
  }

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
      content: const [],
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
}
