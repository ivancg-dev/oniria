/// Filtros aplicables al listado de entradas y a las exportaciones.
class EntryFilters {
  final String query;
  final String title;
  final String text;
  final String tag;
  final String? genre;
  final bool favoritesOnly;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  const EntryFilters({
    this.query = '',
    this.title = '',
    this.text = '',
    this.tag = '',
    this.genre,
    this.favoritesOnly = false,
    this.dateFrom,
    this.dateTo,
  });

  bool get hasAny =>
      query.trim().isNotEmpty ||
      title.trim().isNotEmpty ||
      text.trim().isNotEmpty ||
      tag.trim().isNotEmpty ||
      genre != null ||
      favoritesOnly ||
      dateFrom != null ||
      dateTo != null;

  /// Crea una copia manteniendo los campos que no se indican.
  EntryFilters copyWith({
    String? query,
    String? title,
    String? text,
    String? tag,
    Object? genre = _unchangedGenre,
    bool? favoritesOnly,
    Object? dateFrom = _unchangedDate,
    Object? dateTo = _unchangedDate,
  }) {
    return EntryFilters(
      query: query ?? this.query,
      title: title ?? this.title,
      text: text ?? this.text,
      tag: tag ?? this.tag,
      genre: identical(genre, _unchangedGenre) ? this.genre : genre as String?,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      dateFrom: identical(dateFrom, _unchangedDate)
          ? this.dateFrom
          : dateFrom as DateTime?,
      dateTo: identical(dateTo, _unchangedDate)
          ? this.dateTo
          : dateTo as DateTime?,
    );
  }

  /// Limpia espacios y normaliza fechas para enviar filtros consistentes.
  EntryFilters normalized() {
    return EntryFilters(
      query: query.trim(),
      title: title.trim(),
      text: text.trim(),
      tag: tag.trim(),
      genre: genre?.trim().isEmpty == true ? null : genre?.trim(),
      favoritesOnly: favoritesOnly,
      dateFrom: _dateOnly(dateFrom),
      dateTo: _dateOnly(dateTo),
    );
  }

  static DateTime? _dateOnly(DateTime? value) {
    if (value == null) {
      return null;
    }

    return DateTime(value.year, value.month, value.day);
  }
}

const Object _unchangedGenre = Object();
const Object _unchangedDate = Object();
