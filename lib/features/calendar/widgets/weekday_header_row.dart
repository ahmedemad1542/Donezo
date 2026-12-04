import 'package:flutter/material.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';

class WeekdayHeaderRow extends StatelessWidget {
  const WeekdayHeaderRow({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );

    return Row(
      children: [
        for (var weekday = DateTime.monday;
            weekday <= DateTime.sunday;
            weekday++)
          Expanded(
            child: Center(
              child: Text(DateLabels.weekdayShort(weekday), style: style),
            ),
          ),
      ],
    );
  }
}
