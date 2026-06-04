import 'json_utils.dart';

class CalendarDayCount {
  final DateTime date;
  final int count;

  const CalendarDayCount({required this.date, required this.count});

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
