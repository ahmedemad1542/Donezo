import 'package:equatable/equatable.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/calendar/model/calendar_bounds.dart';
import 'package:daily_tasks/features/statistics/model/period_statistics.dart';
import 'package:daily_tasks/features/statistics/model/stats_period.dart';
import 'package:daily_tasks/features/statistics/model/stats_period_type.dart';
import 'package:daily_tasks/features/statistics/model/task_ranking.dart';

sealed class StatisticsState extends Equatable {
  const StatisticsState();
}

final class StatisticsLoading extends StatisticsState {
  const StatisticsLoading();

  @override
  List<Object?> get props => const [];
}

final class StatisticsFailure extends StatisticsState {
  const StatisticsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class StatisticsReady extends StatisticsState {
  const StatisticsReady({
    required this.period,
    required this.statistics,
    required this.taskRanking,
    required this.todayKey,
  });

  final StatsPeriod period;
  final PeriodStatistics statistics;
  final TaskRanking taskRanking;
  final String todayKey;

  StatsPeriodType get periodType => period.type;

  bool get isCurrentPeriod => period.containsKey(todayKey);

  bool get canGoPrevious => period.start.isAfter(CalendarBounds.first);

  bool get canGoNext =>
      !period.next().start.isAfter(DateKeys.toDate(todayKey));

  @override
  List<Object?> get props => [period, statistics, taskRanking, todayKey];
}
