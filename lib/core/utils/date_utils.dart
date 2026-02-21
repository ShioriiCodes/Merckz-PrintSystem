/// Safe date/time boundaries and formatting. Use for dashboard "today" and cutoff dateKey (YYYY-MM-DD local).
class AppDateUtils {
  AppDateUtils._();

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime endOfDay(DateTime date) {
    return startOfDay(date).add(const Duration(days: 1));
  }

  /// Format as YYYY-MM-DD (local). Use for cutoff dateKey and display.
  static String formatDate(DateTime? date) {
    if (date == null) return '';
    final y = date.year;
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Format as YYYY-MM-DD HH:mm. Safe for display.
  static String formatDateTime(DateTime? date) {
    if (date == null) return '';
    final dateStr = formatDate(date);
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$dateStr $h:$min';
  }

  /// Parse date string (YYYY-MM-DD) or DateTime; returns null on failure.
  static DateTime? parseDateSafe(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      final d = DateTime.tryParse(value);
      if (d != null) return d;
      final parts = value.split('-');
      if (parts.length >= 3) {
        final y = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final d = int.tryParse(parts[2]);
        if (y != null && m != null && d != null) {
          return DateTime(y, m, d);
        }
      }
    }
    return null;
  }
}
