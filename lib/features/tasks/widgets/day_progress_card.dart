import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/core/widgets/animated_progress_bar.dart';
import 'package:daily_tasks/core/widgets/app_card.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';
import 'package:daily_tasks/features/tasks/widgets/task_counts_row.dart';

class DayProgressCard extends StatelessWidget {
  const DayProgressCard({super.key, required this.plan});

  final DayPlan plan;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final finishedAt = plan.record.finishedAt;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_title, style: textTheme.titleMedium),
          if (finishedAt != null)
            Text(
              'Finished at ${DateLabels.time(finishedAt)}',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          SizedBox(height: AppSpacing.md.s),
          AnimatedProgressBar(value: plan.progress),
          SizedBox(height: AppSpacing.lg.s),
          TaskCountsRow(
            completed: plan.completedCount,
            remaining: plan.remainingCount,
            total: plan.totalCount,
          ),
          if (plan.isFinished) ...[
            SizedBox(height: AppSpacing.md.s),
            Text(
              _summary,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String get _title {
    return switch (plan.status) {
      DayStatus.planning => 'Plan',
      DayStatus.active => 'Progress',
      DayStatus.finished => 'Daily summary',
    };
  }

  String get _summary {
    final remaining = plan.remainingCount;
    if (remaining == 0) return 'All tasks completed.';
    return '$remaining ${remaining == 1 ? 'task' : 'tasks'} left unfinished.';
  }
}
