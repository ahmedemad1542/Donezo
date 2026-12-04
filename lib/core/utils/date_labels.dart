abstract final class DateLabels {
  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _weekdaysShort = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String weekdayShort(int weekday) => _weekdaysShort[weekday - 1];

  static String monthName(int month) => _months[month - 1];

  static String monthShort(int month) => _months[month - 1].substring(0, 3);

  static String monthYear(DateTime date) =>
      '${_months[date.month - 1]} ${date.year}';

  static String longDate(DateTime date) =>
      '${_weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';

  static String shortDate(DateTime date) =>
      '${date.day} ${monthShort(date.month)} ${date.year}';

  static String dayMonth(DateTime date) =>
      '${date.day} ${monthShort(date.month)}';

  static String dayLabel(DateTime date) =>
      '${weekdayShort(date.weekday)}, ${dayMonth(date)}';

  static String dateRange(DateTime start, DateTime end) {
    if (start.year != end.year) return '${shortDate(start)} – ${shortDate(end)}';
    if (start.month != end.month) {
      return '${dayMonth(start)} – ${shortDate(end)}';
    }
    return '${start.day} – ${shortDate(end)}';
  }

  static String time(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
