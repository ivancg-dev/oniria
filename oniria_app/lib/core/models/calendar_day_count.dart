import 'json_utils.dart';

/// Numero de entradas escritas en un dia concreto del calendario.
class CalendarDayCount {
  final DateTime date;
  final int count;

  const CalendarDayCount({required this.date, required this.count});

  /// Construye el recuento diario desde la respuesta JSON de la API.
  factory CalendarDayCount.fromJson(Map<String, dynamic> json) {
    final value = requireString(json, 'date');
    final parsedDate = DateTime.tryParse(value);

    if (parsedDate == null) {
      throw FormatException('date must be an ISO date.');
    }

    return CalendarDayCount(
      date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      count: readInt(json, 'count'),
    );
  }
}
