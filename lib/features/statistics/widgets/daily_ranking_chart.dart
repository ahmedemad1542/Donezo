import 'package:flutter/material.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/features/statistics/model/chart_axis.dart';
import 'package:daily_tasks/features/statistics/model/period_statistics.dart';
import 'package:daily_tasks/features/statistics/widgets/chart_card.dart';
import 'package:daily_tasks/features/statistics/widgets/day_tooltip.dart';
import 'package:daily_tasks/features/statistics/widgets/period_productivity_chart.dart';
import 'package:daily_tasks/features/statistics/widgets/stats_bar_chart.dart';

class DailyRankingChart extends StatelessWidget {
  const DailyRankingChart({super.key, required this.statistics});

  final PeriodStatistics statistics;

  @override
  Widget build(BuildContext context) {
    final best = {for (final day in statistics.bestDays) day.dateKey};

    return ChartCard(
      title: 'Daily ranking',
      subtitle: 'Days from highest to lowest completion',
      child: statistics.ranking.isEmpty
          ? const ChartEmpty(message: 'No finished days to rank yet.')
          : StatsBarChart(
              semanticLabel: 'Daily productivity ranking bar chart',
              axis: ChartAxis.percent,
              yLabel: PeriodProductivityChart.percentLabel,
              slotWidth: 52,
              bars: [
                for (final day in statistics.ranking)
                  ChartBar(
                    label: DateLabels.dayMonth(DateKeys.toDate(day.dateKey)),
                    value: day.percentage.toDouble(),
                    tooltip: dayTooltip(day.dateKey, day),
                    highlighted: best.contains(day.dateKey),
                  ),
              ],
            ),
    );
  }
}
