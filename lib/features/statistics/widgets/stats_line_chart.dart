import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:daily_tasks/features/statistics/model/chart_axis.dart';

class ChartPoint {
  const ChartPoint({
    required this.x,
    required this.value,
    required this.tooltip,
  });

  final int x;
  final double value;
  final String tooltip;
}

class StatsLineChart extends StatelessWidget {
  const StatsLineChart({
    super.key,
    required this.points,
    required this.pointCount,
    required this.axis,
    required this.xLabel,
    this.yLabel = _defaultYLabel,
    this.height = 220,
    this.slotWidth = 22,
    this.semanticLabel,
  });

  static const double _axisWidth = 44;

  final List<ChartPoint> points;
  final int pointCount;
  final ChartAxis axis;
  final String? Function(int index) xLabel;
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
          final needed = pointCount * slotWidth + _axisWidth;
          final scrolls = needed > constraints.maxWidth;
          final chart = SizedBox(
            width: scrolls ? needed : constraints.maxWidth,
            height: height,
            child: LineChart(_data(context)),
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

  LineChartData _data(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        );
    final pointsByX = {for (final point in points) point.x: point};

    return LineChartData(
      minX: 0,
      maxX: (pointCount - 1 < 1 ? 1 : pointCount - 1).toDouble(),
      minY: 0,
      maxY: axis.maxY,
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
              if (value != index.toDouble()) return const SizedBox.shrink();
              final label = xLabel(index);
              if (label == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(label, style: labelStyle),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: [
            for (final point in points)
              FlSpot(point.x.toDouble(), point.value),
          ],
          color: colorScheme.primary,
          barWidth: 3,
          isCurved: false,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: colorScheme.primary.withValues(alpha: 0.12),
          ),
        ),
      ],
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => colorScheme.inverseSurface,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItems: (spots) => [
            for (final spot in spots)
              LineTooltipItem(
                pointsByX[spot.x.toInt()]?.tooltip ?? '',
                TextStyle(
                  color: colorScheme.onInverseSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
