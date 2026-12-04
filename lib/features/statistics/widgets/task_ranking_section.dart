import 'package:flutter/material.dart';
import 'package:daily_tasks/core/widgets/app_card.dart';
import 'package:daily_tasks/core/widgets/section_header.dart';
import 'package:daily_tasks/features/statistics/model/task_metric.dart';
import 'package:daily_tasks/features/statistics/model/task_ranking.dart';
import 'package:daily_tasks/features/statistics/model/task_stat.dart';
import 'package:daily_tasks/features/statistics/widgets/ranked_progress_tile.dart';

class TaskRankingSection extends StatelessWidget {
  const TaskRankingSection({
    super.key,
    required this.ranking,
    required this.onMetricChanged,
  });

  final TaskRanking ranking;
  final ValueChanged<TaskMetric> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    final mostIds = {for (final task in ranking.mostCompleted) task.templateId};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Recurring tasks'),
        SegmentedButton<TaskMetric>(
          segments: const [
            ButtonSegment<TaskMetric>(
              value: TaskMetric.completions,
              label: Text('Completions'),
            ),
            ButtonSegment<TaskMetric>(
              value: TaskMetric.percentage,
              label: Text('Percentage'),
            ),
          ],
          selected: {ranking.metric},
          onSelectionChanged: (selection) => onMetricChanged(selection.first),
        ),
        const SizedBox(height: 12),
        if (ranking.ranked.isEmpty)
          Text(
            'No recurring tasks were scheduled in this period.',
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else ...[
          _Highlights(ranking: ranking),
          const SectionHeader(title: 'Ranking'),
          for (var index = 0; index < ranking.ranked.length; index++)
            RankedProgressTile(
              key: ValueKey<String>('task-rank-${ranking.ranked[index].templateId}'),
              rank: index + 1,
              title: ranking.ranked[index].title,
              subtitle: '${ranking.ranked[index].completed} of '
                  '${ranking.ranked[index].scheduled} completed',
              value: ranking.ranked[index].rate,
              highlighted: mostIds.contains(ranking.ranked[index].templateId),
            ),
        ],
      ],
    );
  }
}

class _Highlights extends StatelessWidget {
  const _Highlights({required this.ranking});

  final TaskRanking ranking;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HighlightBlock(
            title: 'Most frequently completed',
            icon: Icons.trending_up,
            tasks: ranking.mostCompleted,
          ),
          if (ranking.leastCompleted.isNotEmpty) ...[
            const SizedBox(height: 12),
            _HighlightBlock(
              title: 'Least frequently completed',
              icon: Icons.trending_down,
              tasks: ranking.leastCompleted,
            ),
          ],
        ],
      ),
    );
  }
}

class _HighlightBlock extends StatelessWidget {
  const _HighlightBlock({
    required this.title,
    required this.icon,
    required this.tasks,
  });

  final String title;
  final IconData icon;
  final List<TaskStat> tasks;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Text(title, style: textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: 6),
        if (tasks.isEmpty)
          Text('None yet.', style: textTheme.bodySmall)
        else
          for (final task in tasks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${task.completed} of ${task.scheduled}'
                    ' (${task.percentage}%)',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
