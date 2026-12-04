import 'package:flutter/material.dart';
import 'package:daily_tasks/features/statistics/model/chart_axis.dart';
import 'package:daily_tasks/features/statistics/model/task_metric.dart';
import 'package:daily_tasks/features/statistics/model/task_ranking.dart';
import 'package:daily_tasks/features/statistics/model/task_stat.dart';
import 'package:daily_tasks/features/statistics/widgets/chart_card.dart';
import 'package:daily_tasks/features/statistics/widgets/period_productivity_chart.dart';
import 'package:daily_tasks/features/statistics/widgets/stats_bar_chart.dart';

class TaskFrequencyChart extends StatelessWidget {
  const TaskFrequencyChart({super.key, required this.ranking});

  static const int maxBars = 8;
  static const int _labelLength = 8;

  final TaskRanking ranking;

  @override
  Widget build(BuildContext context) {
    final byCompletions = ranking.metric == TaskMetric.completions;
    final tasks = ranking.ranked.take(maxBars).toList();
    final highest = tasks.fold<int>(
      0,
      (top, task) => task.completed > top ? task.completed : top,
    );

    return ChartCard(
      title: byCompletions
          ? 'Recurring task completions'
          : 'Recurring task completion rate',
      subtitle: ranking.ranked.length > maxBars
          ? 'Top $maxBars of ${ranking.ranked.length} recurring tasks'
          : 'Completed instances per recurring task',
      child: tasks.isEmpty
          ? const ChartEmpty(
              message: 'No recurring tasks were scheduled in this period.',
            )
          : StatsBarChart(
              semanticLabel: 'Recurring task completion bar chart',
              axis: byCompletions
                  ? ChartAxis.forCount(highest)
                  : ChartAxis.percent,
              yLabel: byCompletions
                  ? (value) => '${value.round()}'
                  : PeriodProductivityChart.percentLabel,
              bars: [
                for (var index = 0; index < tasks.length; index++)
                  ChartBar(
                    label: _shorten(tasks[index].title),
                    value: byCompletions
                        ? tasks[index].completed.toDouble()
                        : tasks[index].percentage.toDouble(),
                    tooltip: tooltip(tasks[index]),
                    highlighted: index == 0 && tasks[index].completed > 0,
                  ),
              ],
            ),
    );
  }

  static String tooltip(TaskStat task) {
    return '${task.title}\n${task.completed} of ${task.scheduled} completed '
        '(${task.percentage}%)';
  }

  static String _shorten(String title) {
    return title.length > _labelLength
        ? '${title.substring(0, _labelLength - 1)}…'
        : title;
  }
}
