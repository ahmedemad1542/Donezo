import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/statistics/model/day_slot.dart';
import 'package:daily_tasks/features/statistics/model/day_stat.dart';
import 'package:daily_tasks/features/statistics/model/period_statistics.dart';
import 'package:daily_tasks/features/statistics/model/stats_period.dart';
import 'package:daily_tasks/features/statistics/model/task_metric.dart';
import 'package:daily_tasks/features/statistics/model/task_ranking.dart';
import 'package:daily_tasks/features/statistics/model/task_stat.dart';
import 'package:daily_tasks/features/tasks/model/daily_record.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';

class StatisticsCalculator {
  const StatisticsCalculator();

  static const int _bestDayCount = 3;

  PeriodStatistics calculate({
    required StatsPeriod period,
    required List<DailyRecord> records,
    required List<DailyTask> tasks,
  }) {
    final tasksByDate = <String, List<DailyTask>>{};
    for (final task in tasks) {
      if (!period.containsKey(task.dateKey)) continue;
      (tasksByDate[task.dateKey] ??= []).add(task);
    }

    final inPeriod = records
        .where((record) => period.containsKey(record.dateKey))
        .toList()
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));

    final days = <DayStat>[];
    final accumulators = <String, _TaskAccumulator>{};
    var inProgressDays = 0;

    for (final record in inPeriod) {
      final dayTasks = tasksByDate[record.dateKey] ?? const <DailyTask>[];
      if (dayTasks.isEmpty) continue;
      if (record.status != DayStatus.finished) {
        if (record.status == DayStatus.active) inProgressDays++;
        continue;
      }

      days.add(
        DayStat(
          dateKey: record.dateKey,
          completed: dayTasks.where((task) => task.isCompleted).length,
          total: dayTasks.length,
        ),
      );

      for (final task in dayTasks) {
        final templateId = task.templateId;
        if (templateId == null) continue;
        accumulators
            .putIfAbsent(templateId, () => _TaskAccumulator(templateId))
            .add(task);
      }
    }

    final statsByDate = {for (final day in days) day.dateKey: day};
    final ranking = _rankDays(days);

    return PeriodStatistics(
      period: period,
      days: days,
      slots: [
        for (final date in period.days)
          DaySlot(
            dateKey: DateKeys.fromDate(date),
            stat: statsByDate[DateKeys.fromDate(date)],
          ),
      ],
      ranking: ranking,
      bestDays: ranking
          .where((day) => day.completed > 0)
          .take(_bestDayCount)
          .toList(),
      tasks: TaskRanking.sorted(
        [for (final accumulator in accumulators.values) accumulator.toStat()],
        TaskMetric.completions,
      ),
      inProgressDays: inProgressDays,
    );
  }

  List<DayStat> _rankDays(List<DayStat> days) {
    int compare(DayStat a, DayStat b) {
      final rate = b.rate.compareTo(a.rate);
      if (rate != 0) return rate;
      final completed = b.completed.compareTo(a.completed);
      if (completed != 0) return completed;
      final total = b.total.compareTo(a.total);
      return total != 0 ? total : a.dateKey.compareTo(b.dateKey);
    }

    return [...days]..sort(compare);
  }
}

class _TaskAccumulator {
  _TaskAccumulator(this.templateId);

  final String templateId;
  String title = '';
  int scheduled = 0;
  int completed = 0;

  void add(DailyTask task) {
    title = task.title;
    scheduled++;
    if (task.isCompleted) completed++;
  }

  TaskStat toStat() {
    return TaskStat(
      templateId: templateId,
      title: title,
      scheduled: scheduled,
      completed: completed,
    );
  }
}
