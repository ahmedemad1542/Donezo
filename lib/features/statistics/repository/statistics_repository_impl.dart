import 'package:daily_tasks/core/utils/stream_merge.dart';
import 'package:daily_tasks/features/statistics/model/period_statistics.dart';
import 'package:daily_tasks/features/statistics/model/stats_period.dart';
import 'package:daily_tasks/features/statistics/repository/statistics_calculator.dart';
import 'package:daily_tasks/features/statistics/repository/statistics_repository.dart';
import 'package:daily_tasks/features/tasks/repository/daily_record_repository.dart';
import 'package:daily_tasks/features/tasks/repository/daily_task_repository.dart';

class StatisticsRepositoryImpl implements StatisticsRepository {
  StatisticsRepositoryImpl({
    required DailyRecordRepository records,
    required DailyTaskRepository dailyTasks,
    StatisticsCalculator calculator = const StatisticsCalculator(),
  })  : _records = records,
        _dailyTasks = dailyTasks,
        _calculator = calculator;

  final DailyRecordRepository _records;
  final DailyTaskRepository _dailyTasks;
  final StatisticsCalculator _calculator;

  @override
  Stream<void> get changes =>
      mergeChanges(_records.changes, _dailyTasks.changes);

  @override
  Future<PeriodStatistics> getPeriod(StatsPeriod period) async {
    final records = await _records.getRange(period.startKey, period.endKey);
    final tasks = await _dailyTasks.getRange(period.startKey, period.endKey);
    return _calculator.calculate(
      period: period,
      records: records,
      tasks: tasks,
    );
  }
}
