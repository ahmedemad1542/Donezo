import 'package:equatable/equatable.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/statistics/model/stats_period_type.dart';

class StatsPeriod extends Equatable {
  const StatsPeriod._(this.type, this.start, this.end);

  factory StatsPeriod.week(DateTime anchor) {
    final day = DateKeys.dateOnly(anchor);
    final start = DateTime(day.year, day.month, day.day - (day.weekday - 1));
    return StatsPeriod._(
      StatsPeriodType.week,
      start,
      DateTime(start.year, start.month, start.day + 6),
    );
  }

  factory StatsPeriod.month(DateTime anchor) {
    return StatsPeriod._(
      StatsPeriodType.month,
      DateTime(anchor.year, anchor.month),
      DateTime(anchor.year, anchor.month + 1, 0),
    );
  }

  factory StatsPeriod.of(StatsPeriodType type, DateTime anchor) {
    return switch (type) {
      StatsPeriodType.week => StatsPeriod.week(anchor),
      StatsPeriodType.month => StatsPeriod.month(anchor),
    };
  }

  final StatsPeriodType type;
  final DateTime start;
  final DateTime end;

  String get startKey => DateKeys.fromDate(start);
  String get endKey => DateKeys.fromDate(end);
  String get key => '${type.name}:$startKey';

  List<DateTime> get days {
    final result = <DateTime>[];
    for (var day = start; !day.isAfter(end); day = DateTime(day.year, day.month, day.day + 1)) {
      result.add(day);
    }
    return result;
  }

  StatsPeriod previous() {
    return switch (type) {
      StatsPeriodType.week => StatsPeriod.week(
          DateTime(start.year, start.month, start.day - 7),
        ),
      StatsPeriodType.month => StatsPeriod.month(
          DateTime(start.year, start.month - 1),
        ),
    };
  }

  StatsPeriod next() {
    return switch (type) {
      StatsPeriodType.week => StatsPeriod.week(
          DateTime(start.year, start.month, start.day + 7),
        ),
      StatsPeriodType.month => StatsPeriod.month(
          DateTime(start.year, start.month + 1),
        ),
    };
  }

  bool contains(DateTime date) {
    final day = DateKeys.dateOnly(date);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  bool containsKey(String dateKey) =>
      dateKey.compareTo(startKey) >= 0 && dateKey.compareTo(endKey) <= 0;

  @override
  List<Object?> get props => [type, start, end];
}
