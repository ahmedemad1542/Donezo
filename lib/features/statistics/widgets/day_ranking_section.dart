import 'package:flutter/material.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/core/widgets/section_header.dart';
import 'package:daily_tasks/features/statistics/model/period_statistics.dart';
import 'package:daily_tasks/features/statistics/widgets/ranked_progress_tile.dart';

class DayRankingSection extends StatelessWidget {
  const DayRankingSection({super.key, required this.statistics});

  final PeriodStatistics statistics;

  @override
  Widget build(BuildContext context) {
    final best = {for (final day in statistics.bestDays) day.dateKey};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Best days'),
        if (statistics.bestDays.isEmpty)
          Text(
            'No day has a completed task yet.',
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final day in statistics.bestDays)
                Chip(
                  avatar: const Icon(
                    Icons.star,
                    size: 18,
                    color: AppColors.partial,
                  ),
                  label: Text(
                    '${DateLabels.dayLabel(DateKeys.toDate(day.dateKey))}'
                    ' - ${day.percentage}%',
                  ),
                ),
            ],
          ),
        const SectionHeader(title: 'Daily ranking'),
        for (var index = 0; index < statistics.ranking.length; index++)
          RankedProgressTile(
            key: ValueKey<String>('day-rank-${statistics.ranking[index].dateKey}'),
            rank: index + 1,
            title: DateLabels.dayLabel(
              DateKeys.toDate(statistics.ranking[index].dateKey),
            ),
            subtitle: '${statistics.ranking[index].completed} of '
                '${statistics.ranking[index].total} tasks completed',
            value: statistics.ranking[index].rate,
            highlighted: best.contains(statistics.ranking[index].dateKey),
          ),
      ],
    );
  }
}
