abstract final class CalendarBounds {
  static final DateTime first = DateTime(2020, 1, 1);
  static final DateTime last = DateTime(2100, 12, 31);

  static DateTime clampMonth(DateTime value) {
    final month = DateTime(value.year, value.month);
    final firstMonth = DateTime(first.year, first.month);
    final lastMonth = DateTime(last.year, last.month);
    if (month.isBefore(firstMonth)) return firstMonth;
    if (month.isAfter(lastMonth)) return lastMonth;
    return month;
  }

  static bool contains(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return !day.isBefore(first) && !day.isAfter(last);
  }
}
