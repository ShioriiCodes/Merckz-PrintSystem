class AppDateUtils {
  AppDateUtils._();

  static DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime endOfDay(DateTime d) =>
      DateTime(d.year, d.month, d.day, 23, 59, 59, 999);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isWithinInclusive(DateTime value, DateTime start, DateTime end) {
    final v = value.millisecondsSinceEpoch;
    return v >= start.millisecondsSinceEpoch && v <= end.millisecondsSinceEpoch;
  }
}

