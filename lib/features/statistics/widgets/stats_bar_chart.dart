import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';
import 'package:daily_tasks/features/statistics/model/chart_axis.dart';

class ChartBar {
  const ChartBar({
    required this.label,
    required this.value,
    required this.tooltip,
    this.highlighted = false,
  });

  final String label;
  final double value;
  final String tooltip;
  final bool highlighted;
}

class StatsBarChart extends StatelessWidget {
  const StatsBarChart({
    super.key,
    required this.bars,
    required this.axis,
    this.yLabel = _defaultYLabel,
    this.height = 220,
    this.slotWidth = 44,
    this.semanticLabel,
  });

  static const double _axisWidth = 44;

  final List<ChartBar> bars;
  final ChartAxis axis;
  final String Function(double value) yLabel;
  final double height;
  final double slotWidth;
  final String? semanticLabel;

  static String _defaultYLabel(double value) => '${value.round()}';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final needed = bars.length * slotWidth + _axisWidth;
          final scrolls = needed > constraints.maxWidth;
          final chart = SizedBox(
            width: scrolls ? needed : constraints.maxWidth,
            height: height,
            child: BarChart(_data(context, constraints.maxWidth, scrolls)),
          );
          return scrolls
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: chart,
                )
              : chart;
        },
      ),
    );
  }

  BarChartData _data(BuildContext context, double maxWidth, bool scrolls) {
    final colorScheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        );
    final slot = scrolls || bars.isEmpty
        ? slotWidth
        : (maxWidth - _axisWidth) / bars.length;
    final barWidth = (slot * 0.6).clamp(6.0, 28.0).toDouble();

    return BarChartData(
      minY: 0,
      maxY: axis.maxY,
      alignment: BarChartAlignment.spaceAround,
      barGroups: [
        for (var index = 0; index < bars.length; index++)
          BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: bars[index].value,
                width: barWidth,
                color: bars[index].highlighted
                    ? AppColors.completed
                    : colorScheme.primary,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: axis.maxY,
                  color: colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
      ],
      gridData: FlGridData(
        drawVerticalLine: false,
        horizontalInterval: axis.interval,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: colorScheme.outlineVariant, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: _axisWidth,
            interval: axis.interval,
            getTitlesWidget: (value, meta) => Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                yLabel(value),
                textAlign: TextAlign.right,
                style: labelStyle,
              ),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (value != index.toDouble() ||
                  index < 0 ||
                  index >= bars.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: slot - 2,
                  child: Text(
                    bars[index].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: labelStyle,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          getTooltipColor: (_) => colorScheme.inverseSurface,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
            bars[groupIndex].tooltip,
            TextStyle(
              color: colorScheme.onInverseSurface,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
