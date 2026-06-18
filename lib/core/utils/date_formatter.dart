import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _displayFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _isoFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');

  static String toDisplay(DateTime date) => _displayFormat.format(date);

  static String toIso(DateTime date) => _isoFormat.format(date);

  static String toDateTimeDisplay(DateTime date) =>
      _dateTimeFormat.format(date);

  static DateTime? fromIso(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return _isoFormat.parse(value);
    } catch (_) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return null;
      }
    }
  }
}
