import 'package:flutter/material.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/features/statistics/model/stats_period.dart';
import 'package:daily_tasks/features/statistics/model/stats_period_type.dart';

class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    super.key,
    required this.period,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.isCurrent,
    required this.onTypeChanged,
    required this.onPrevious,
    required this.onNext,
    required this.onCurrent,
  });

  final StatsPeriod period;
  final bool canGoPrevious;
  final bool canGoNext;
  final bool isCurrent;
  final ValueChanged<StatsPeriodType> onTypeChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onCurrent;

  @override
  Widget build(BuildContext context) {
    final isWeek = period.type == StatsPeriodType.week;
    final unit = isWeek ? 'week' : 'month';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<StatsPeriodType>(
          segments: const [
            ButtonSegment<StatsPeriodType>(
              value: StatsPeriodType.week,
              icon: Icon(Icons.view_week_outlined),
              label: Text('Weekly'),
            ),
            ButtonSegment<StatsPeriodType>(
              value: StatsPeriodType.month,
              icon: Icon(Icons.calendar_view_month_outlined),
              label: Text('Monthly'),
            ),
          ],
          selected: {period.type},
          onSelectionChanged: (selection) => onTypeChanged(selection.first),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              tooltip: 'Previous $unit',
              onPressed: canGoPrevious ? onPrevious : null,
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    isWeek
                        ? DateLabels.dateRange(period.start, period.end)
                        : DateLabels.monthYear(period.start),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (!isCurrent)
                    TextButton(
                      onPressed: onCurrent,
                      child: Text('This $unit'),
                    ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              tooltip: 'Next $unit',
              onPressed: canGoNext ? onNext : null,
            ),
          ],
        ),
      ],
    );
  }
}
