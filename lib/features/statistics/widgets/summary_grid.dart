import 'package:flutter/material.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/features/statistics/model/period_statistics.dart';
import 'package:daily_tasks/features/statistics/widgets/stat_tile.dart';

class StatsSummaryGrid extends StatelessWidget {
  const StatsSummaryGrid({super.key, required this.statistics});

  static const double _spacing = 12;

  final PeriodStatistics statistics;

  @override
  Widget build(BuildContext context) {
    final best = statistics.mostProductiveDay;
    final tiles = [
      StatTile(
        label: 'Completed tasks',
        value: '${statistics.totalCompleted}',
        caption: 'of ${statistics.totalTasks} tasks',
        valueColor: AppColors.completed,
      ),
      StatTile(
        label: 'Incomplete tasks',
        value: '${statistics.totalIncomplete}',
        caption: 'across ${statistics.days.length} finished '
            '${statistics.days.length == 1 ? 'day' : 'days'}',
      ),
      StatTile(
        label: 'Average daily completion',
        value: '${statistics.averageDailyPercentage ?? 0}%',
        caption: 'mean of each day',
      ),
      StatTile(
        label: 'Overall productivity',
        value: '${statistics.overallPercentage ?? 0}%',
        caption: 'all tasks combined',
      ),
      StatTile(
        label: 'Most productive day',
        value: best == null
            ? '-'
            : DateLabels.dayLabel(DateKeys.toDate(best.dateKey)),
        caption: best == null
            ? null
            : '${best.completed} of ${best.total} (${best.percentage}%)',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 760 ? 5 : (width >= 480 ? 3 : 2);
        final tileWidth = (width - _spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: _spacing,
          runSpacing: _spacing,
          children: [
            for (final tile in tiles) SizedBox(width: tileWidth, child: tile),
          ],
        );
      },
    );
  }
}
