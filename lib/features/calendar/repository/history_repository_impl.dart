import 'package:daily_tasks/core/utils/stream_merge.dart';
import 'package:daily_tasks/features/calendar/model/day_summary.dart';
import 'package:daily_tasks/features/calendar/model/month_summary.dart';
import 'package:daily_tasks/features/calendar/repository/history_repository.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/repository/daily_record_repository.dart';
import 'package:daily_tasks/features/tasks/repository/daily_task_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  HistoryRepositoryImpl({
    required DailyRecordRepository records,
    required DailyTaskRepository dailyTasks,
  })  : _records = records,
        _dailyTasks = dailyTasks;

  final DailyRecordRepository _records;
  final DailyTaskRepository _dailyTasks;

  @override
  Stream<void> get changes =>
      mergeChanges(_records.changes, _dailyTasks.changes);

  @override
  Future<MonthSummary> getMonth(int year, int month) async {
    final key = MonthSummary.keyFor(year, month);
    final records = await _records.getRange('$key-01', '$key-31');
    final tasks = await _dailyTasks.getRange('$key-01', '$key-31');

    final tasksByDate = <String, List<DailyTask>>{};
    for (final task in tasks) {
      (tasksByDate[task.dateKey] ??= []).add(task);
    }

    return MonthSummary(
      year: year,
      month: month,
      days: {
        for (final record in records)
          record.dateKey: DaySummary.fromPlan(
            DayPlan(
              record: record,
              tasks: tasksByDate[record.dateKey] ?? const [],
            ),
          ),
      },
    );
  }

  @override
  Future<DayPlan?> getDay(String dateKey) async {
    final record = await _records.getByDate(dateKey);
    if (record == null) return null;
    return DayPlan(
      record: record,
      tasks: await _dailyTasks.getByDate(dateKey),
    );
  }
}
