import 'package:flutter/material.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/features/statistics/model/chart_axis.dart';
import 'package:daily_tasks/features/statistics/model/period_statistics.dart';
import 'package:daily_tasks/features/statistics/model/stats_period_type.dart';
import 'package:daily_tasks/features/statistics/widgets/chart_card.dart';
import 'package:daily_tasks/features/statistics/widgets/day_tooltip.dart';
import 'package:daily_tasks/features/statistics/widgets/stats_bar_chart.dart';
import 'package:daily_tasks/features/statistics/widgets/stats_line_chart.dart';

class PeriodProductivityChart extends StatelessWidget {
  const PeriodProductivityChart({super.key, required this.statistics});

  final PeriodStatistics statistics;

  static String percentLabel(double value) => '${value.round()}%';

  @override
  Widget build(BuildContext context) {
    final isWeek = statistics.period.type == StatsPeriodType.week;

    return ChartCard(
      title: isWeek ? 'Weekly productivity' : 'Monthly productivity',
      subtitle: 'Completion percentage per finished day',
      child: isWeek ? _weekly() : _monthly(),
    );
  }

  Widget _weekly() {
    if (!statistics.hasData) {
      return const ChartEmpty(message: 'No finished days this week.');
    }
    final best = {for (final day in statistics.bestDays) day.dateKey};

    return StatsBarChart(
      semanticLabel: 'Weekly productivity bar chart',
      axis: ChartAxis.percent,
      yLabel: percentLabel,
      bars: [
        for (final slot in statistics.slots)
          ChartBar(
            label: DateLabels.weekdayShort(
              DateKeys.toDate(slot.dateKey).weekday,
            ),
            value: (slot.stat?.percentage ?? 0).toDouble(),
            tooltip: dayTooltip(slot.dateKey, slot.stat),
            highlighted: best.contains(slot.dateKey),
          ),
      ],
    );
  }

  Widget _monthly() {
    final points = <ChartPoint>[
      for (var index = 0; index < statistics.slots.length; index++)
        if (statistics.slots[index].stat != null)
          ChartPoint(
            x: index,
            value: statistics.slots[index].stat!.percentage.toDouble(),
            tooltip: dayTooltip(
              statistics.slots[index].dateKey,
              statistics.slots[index].stat,
            ),
          ),
    ];
    if (points.length < 2) {
      return const ChartEmpty(
        message: 'Finish at least two days to see the monthly trend.',
      );
    }

    return StatsLineChart(
      semanticLabel: 'Monthly productivity line chart',
      points: points,
      pointCount: statistics.slots.length,
      axis: ChartAxis.percent,
      yLabel: percentLabel,
      xLabel: (index) {
        final day = index + 1;
        return day == 1 || day % 5 == 0 ? '$day' : null;
      },
    );
  }
}
