import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/statistics/model/task_metric.dart';
import 'package:daily_tasks/features/statistics/model/task_stat.dart';

class TaskRanking extends Equatable {
  const TaskRanking({
    required this.metric,
    required this.ranked,
    required this.mostCompleted,
    required this.leastCompleted,
  });

  factory TaskRanking.from(List<TaskStat> stats, TaskMetric metric) {
    final ranked = sorted(stats, metric);
    final most = ranked.where((task) => task.completed > 0).take(_highlights);
    final leastStart = ranked.length > _highlights
        ? (ranked.length - _highlights > _highlights
            ? ranked.length - _highlights
            : _highlights)
        : ranked.length;
    final least = ranked.skip(leastStart).toList().reversed;

    return TaskRanking(
      metric: metric,
      ranked: ranked,
      mostCompleted: most.toList(),
      leastCompleted: least.toList(),
    );
  }

  static const int _highlights = 3;

  static List<TaskStat> sorted(List<TaskStat> stats, TaskMetric metric) {
    int byTitle(TaskStat a, TaskStat b) {
      final title = a.title.toLowerCase().compareTo(b.title.toLowerCase());
      return title != 0 ? title : a.templateId.compareTo(b.templateId);
    }

    int compare(TaskStat a, TaskStat b) {
      final primary = switch (metric) {
        TaskMetric.completions => b.completed.compareTo(a.completed),
        TaskMetric.percentage => b.rate.compareTo(a.rate),
      };
      if (primary != 0) return primary;
      final secondary = switch (metric) {
        TaskMetric.completions => b.rate.compareTo(a.rate),
        TaskMetric.percentage => b.completed.compareTo(a.completed),
      };
      if (secondary != 0) return secondary;
      final scheduled = b.scheduled.compareTo(a.scheduled);
      return scheduled != 0 ? scheduled : byTitle(a, b);
    }

    return [...stats]..sort(compare);
  }

  final TaskMetric metric;
  final List<TaskStat> ranked;
  final List<TaskStat> mostCompleted;
  final List<TaskStat> leastCompleted;

  @override
  List<Object?> get props => [metric, ranked, mostCompleted, leastCompleted];
}
