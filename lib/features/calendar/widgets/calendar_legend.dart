import 'package:flutter/material.dart';
import 'package:daily_tasks/features/calendar/model/day_indicator.dart';
import 'package:daily_tasks/features/calendar/widgets/day_marker.dart';

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _LegendItem(indicator: DayIndicator.completed, label: 'Completed'),
        _LegendItem(indicator: DayIndicator.partial, label: 'Partial'),
        _LegendItem(indicator: DayIndicator.none, label: 'None completed'),
        _LegendItem(indicator: DayIndicator.noPlan, label: 'No plan'),
        _LegendItem(
          indicator: DayIndicator.partial,
          label: 'Not finished',
          isFinished: false,
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.indicator,
    required this.label,
    this.isFinished = true,
  });

  final DayIndicator indicator;
  final String label;
  final bool isFinished;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DayMarker(indicator: indicator, isFinished: isFinished),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
