import 'package:flutter/foundation.dart';

import '../models/entry.dart';
import '../models/entry_filters.dart';
import '../models/entry_statistics.dart';
import '../models/genre.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';

/// Estado compartido de entradas, generos, filtros y estadisticas.
///
/// Actua como puente entre las pantallas y [ApiService]. Las vistas escuchan
/// sus cambios con `ChangeNotifier` para reflejar cargas, errores y resultados.
class EntryStore extends ChangeNotifier {
  static const Object _unchangedGenre = Object();
  static const Object _unchangedDate = Object();

  EntryStore({ApiService? apiService, this.pageSize = 20})
    : _apiService = apiService ?? ApiService.instance;

  final ApiService _apiService;
  final int pageSize;

  List<Entry> _entries = const [];
  List<Entry> _recentEntries = const [];
  List<Genre> _genres = const [];
  EntryStatistics? _statistics;
  ApiException? _entriesError;
  ApiException? _recentEntriesError;
  ApiException? _genresError;
  ApiException? _statsError;
  bool _isLoadingEntries = false;
  bool _isLoadingRecentEntries = false;
  bool _isRefreshing = false;
  bool _isLoadingMore = false;
  bool _isLoadingGenres = false;
  bool _isLoadingStats = false;
  bool _hasMore = true;
  int _page = 0;
  int _requestVersion = 0;
  EntryFilters _filters = const EntryFilters();

  List<Entry> get entries => _entries;
  List<Entry> get recentEntries => _recentEntries;
  List<Genre> get genres => _genres;
  EntryStatistics? get statistics => _statistics;
  ApiException? get entriesError => _entriesError;
  ApiException? get recentEntriesError => _recentEntriesError;
  ApiException? get genresError => _genresError;
  ApiException? get statsError => _statsError;
  bool get isLoadingEntries => _isLoadingEntries;
  bool get isLoadingRecentEntries => _isLoadingRecentEntries;
  bool get isRefreshing => _isRefreshing;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingGenres => _isLoadingGenres;
  bool get isLoadingStats => _isLoadingStats;
  bool get hasMore => _hasMore;
  EntryFilters get filters => _filters;
  String get query => _filters.query;
  String? get selectedGenre => _filters.genre;
  bool get favoritesOnly => _filters.favoritesOnly;

  /// Busca una entrada en las listas cargadas actualmente.
  Entry? findById(int id) {
    for (final entry in _entries) {
      if (entry.id == id) {
        return entry;
      }
    }

    for (final entry in _recentEntries) {
      if (entry.id == id) {
        return entry;
      }
    }

    return null;
  }

  /// Carga los datos iniciales necesarios para la pantalla principal.
  Future<void> initialize() async {
    await Future.wait([loadGenres(), refresh(), loadRecentEntries()]);
  }

  /// Recupera los generos disponibles para formularios y filtros.
  Future<void> loadGenres() async {
    if (_isLoadingGenres) {
      return;
    }

    _isLoadingGenres = true;
    _genresError = null;
    notifyListeners();

    try {
      _genres = await _apiService.getGenres();
    } on ApiException catch (exception) {
      _genresError = exception;
    } finally {
      _isLoadingGenres = false;
      notifyListeners();
    }
  }

  /// Recarga la primera pagina de entradas con los filtros activos.
  Future<void> refresh() async {
    final version = ++_requestVersion;
    final showInitialLoader = _entries.isEmpty;

    _entriesError = null;
    _isLoadingEntries = showInitialLoader;
    _isRefreshing = !showInitialLoader;
    notifyListeners();

    try {
      final result = await _apiService.getEntries(
        page: 0,
        size: pageSize,
        query: _filters.query,
        title: _filters.title,
        text: _filters.text,
        tag: _filters.tag,
        genre: _filters.genre,
        favorite: _filters.favoritesOnly ? true : null,
        dateFrom: _filters.dateFrom,
        dateTo: _filters.dateTo,
      );

      if (version != _requestVersion) {
        return;
      }

      _entries = result.content;
      _page = result.page;
      _hasMore = !result.isLast;
    } on ApiException catch (exception) {
      if (version == _requestVersion) {
        _entriesError = exception;
      }
    } finally {
      if (version == _requestVersion) {
        _isLoadingEntries = false;
        _isRefreshing = false;
        notifyListeners();
      }
    }

    await loadStats();
  }

  /// Actualiza los bloques que se muestran en la pestana de inicio.
  Future<void> refreshHome() async {
    await Future.wait([loadRecentEntries(), loadStats()]);
  }

  /// Carga las entradas recientes usadas en la pestana de inicio.
  Future<void> loadRecentEntries() async {
    if (_isLoadingRecentEntries) {
      return;
    }

    _isLoadingRecentEntries = true;
    _recentEntriesError = null;
    notifyListeners();

    try {
      final result = await _apiService.getEntries(page: 0, size: 4);
      _recentEntries = result.content;
    } on ApiException catch (exception) {
      _recentEntriesError = exception;
    } finally {
      _isLoadingRecentEntries = false;
      notifyListeners();
    }
  }

  /// Carga la pagina siguiente del listado evitando duplicados.
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoadingEntries) {
      return;
    }

    final version = _requestVersion;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _apiService.getEntries(
        page: _page + 1,
        size: pageSize,
        query: _filters.query,
        title: _filters.title,
        text: _filters.text,
        tag: _filters.tag,
        genre: _filters.genre,
        favorite: _filters.favoritesOnly ? true : null,
        dateFrom: _filters.dateFrom,
        dateTo: _filters.dateTo,
      );
      if (version != _requestVersion) {
        return;
      }

      final existingIds = _entries.map((entry) => entry.id).toSet();
      _entries = [
        ..._entries,
        ...result.content.where((entry) => !existingIds.contains(entry.id)),
      ];
      _page = result.page;
      _hasMore = !result.isLast;
    } on ApiException catch (exception) {
      if (version == _requestVersion) {
        _entriesError = exception;
      }
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Carga estadisticas globales o de un periodo concreto.
  Future<void> loadStats({DateTime? dateFrom, DateTime? dateTo}) async {
    if (_isLoadingStats) {
      return;
    }

    _isLoadingStats = true;
    _statsError = null;
    notifyListeners();

    try {
      _statistics = await _apiService.getStats(
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
    } on ApiException catch (exception) {
      _statsError = exception;
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  /// Actualiza filtros y refresca el listado desde la primera pagina.
  Future<void> setFilters({
    String? query,
    String? title,
    String? text,
    String? tag,
    Object? genre = _unchangedGenre,
    bool? favoritesOnly,
    Object? dateFrom = _unchangedDate,
    Object? dateTo = _unchangedDate,
  }) async {
    _filters = EntryFilters(
      query: query ?? _filters.query,
      title: title ?? _filters.title,
      text: text ?? _filters.text,
      tag: tag ?? _filters.tag,
      genre: identical(genre, _unchangedGenre)
          ? _filters.genre
          : genre as String?,
      favoritesOnly: favoritesOnly ?? _filters.favoritesOnly,
      dateFrom: identical(dateFrom, _unchangedDate)
          ? _filters.dateFrom
          : dateFrom as DateTime?,
      dateTo: identical(dateTo, _unchangedDate)
          ? _filters.dateTo
          : dateTo as DateTime?,
    ).normalized();
    await refresh();
  }

  /// Limpia todos los filtros activos y recarga el listado.
  Future<void> clearFilters() async {
    _filters = const EntryFilters();
    await refresh();
  }

  /// Crea una entrada y sincroniza las listas relacionadas.
  Future<Entry> createEntry({
    required String title,
    required String text,
    required int genreId,
    required List<String> tags,
    String? imageUrl,
  }) async {
    final entry = await _apiService.createEntry(
      title: title,
      text: text,
      genreId: genreId,
      tags: tags,
      imageUrl: imageUrl,
    );
    await refresh();
    await loadRecentEntries();
    return entry;
  }

  /// Actualiza una entrada y la conserva en la lista si sigue cumpliendo filtros.
  Future<Entry> updateEntry({
    required int entryId,
    required String title,
    required String text,
    required int genreId,
    required List<String> tags,
    String? imageUrl,
  }) async {
    final entry = await _apiService.updateEntry(
      entryId: entryId,
      title: title,
      text: text,
      genreId: genreId,
      tags: tags,
      imageUrl: imageUrl,
    );
    if (_matchesCurrentFilters(entry)) {
      _replaceEntry(entry);
    } else {
      _entries = _entries.where((item) => item.id != entry.id).toList();
      notifyListeners();
    }
    _replaceRecentEntry(entry);
    notifyListeners();
    await loadStats();
    return entry;
  }

  /// Alterna favorito y mantiene coherente el listado filtrado.
  Future<Entry> toggleFavorite(int entryId) async {
    final entry = await _apiService.toggleFavorite(entryId);

    if (_filters.favoritesOnly && !entry.isFavorite) {
      _entries = _entries.where((item) => item.id != entry.id).toList();
    } else {
      _replaceEntry(entry);
    }

    _replaceRecentEntry(entry);
    notifyListeners();
    await loadStats();
    return entry;
  }

  /// Borra una entrada y refresca contadores derivados.
  Future<void> deleteEntry(int entryId) async {
    await _apiService.deleteEntry(entryId);
    _entries = _entries.where((entry) => entry.id != entryId).toList();
    _recentEntries = _recentEntries
        .where((entry) => entry.id != entryId)
        .toList();
    notifyListeners();
    await Future.wait([loadRecentEntries(), loadStats()]);
  }

  void _replaceEntry(Entry updatedEntry) {
    _entries = _entries
        .map((entry) => entry.id == updatedEntry.id ? updatedEntry : entry)
        .toList(growable: false);
    notifyListeners();
  }

  void _replaceRecentEntry(Entry updatedEntry) {
    _recentEntries = _recentEntries
        .map((entry) => entry.id == updatedEntry.id ? updatedEntry : entry)
        .toList(growable: false);
  }

  bool _matchesCurrentFilters(Entry entry) {
    final filters = _filters.normalized();
    final normalizedQuery = filters.query.toLowerCase();
    final normalizedTitle = filters.title.toLowerCase();
    final normalizedText = filters.text.toLowerCase();
    final normalizedTag = filters.tag.toLowerCase();
    final matchesQuery =
        normalizedQuery.isEmpty ||
        entry.title.toLowerCase().contains(normalizedQuery) ||
        entry.text.toLowerCase().contains(normalizedQuery);
    final matchesTitle =
        normalizedTitle.isEmpty ||
        entry.title.toLowerCase().contains(normalizedTitle);
    final matchesText =
        normalizedText.isEmpty ||
        entry.text.toLowerCase().contains(normalizedText);
    final matchesTag =
        normalizedTag.isEmpty ||
        entry.tags.any((tag) => tag.name.toLowerCase().contains(normalizedTag));
    final matchesGenre =
        filters.genre == null || entry.genre.name == filters.genre;
    final matchesFavorite = !filters.favoritesOnly || entry.isFavorite;
    final matchesDate = _matchesDateRange(
      entry.createdAt,
      filters.dateFrom,
      filters.dateTo,
    );

    return matchesQuery &&
        matchesTitle &&
        matchesText &&
        matchesTag &&
        matchesGenre &&
        matchesFavorite &&
        matchesDate;
  }

  bool _matchesDateRange(
    DateTime? value,
    DateTime? dateFrom,
    DateTime? dateTo,
  ) {
    if (dateFrom == null && dateTo == null) {
      return true;
    }

    if (value == null) {
      return false;
    }

    final date = DateTime(value.year, value.month, value.day);
    return (dateFrom == null || !date.isBefore(dateFrom)) &&
        (dateTo == null || !date.isAfter(dateTo));
  }
}
