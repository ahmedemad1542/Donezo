import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/calendar/model/day_indicator.dart';
import 'package:daily_tasks/features/calendar/model/day_summary.dart';

class MonthSummary extends Equatable {
  const MonthSummary({
    required this.year,
    required this.month,
    required this.days,
  });

  static String keyFor(int year, int month) =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

  final int year;
  final int month;
  final Map<String, DaySummary> days;

  String get key => keyFor(year, month);

  DaySummary? summaryFor(String dateKey) => days[dateKey];

  DayIndicator indicatorFor(String dateKey) =>
      days[dateKey]?.indicator ?? DayIndicator.noPlan;

  bool isFinished(String dateKey) => days[dateKey]?.isFinished ?? false;

  @override
  List<Object?> get props => [year, month, days];
}
