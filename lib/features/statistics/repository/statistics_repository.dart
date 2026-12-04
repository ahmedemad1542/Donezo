import 'package:daily_tasks/features/statistics/model/period_statistics.dart';
import 'package:daily_tasks/features/statistics/model/stats_period.dart';

abstract interface class StatisticsRepository {
  Stream<void> get changes;
  Future<PeriodStatistics> getPeriod(StatsPeriod period);
}
