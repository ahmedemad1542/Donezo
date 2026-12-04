import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';

class WeekdaySelector extends StatelessWidget {
  const WeekdaySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm.s,
      runSpacing: AppSpacing.xs.s,
      children: [
        for (var weekday = DateTime.monday;
            weekday <= DateTime.sunday;
            weekday++)
          FilterChip(
            label: Text(DateLabels.weekdayShort(weekday)),
            selected: selected.contains(weekday),
            onSelected: (isSelected) {
              final next = {...selected};
              if (isSelected) {
                next.add(weekday);
              } else {
                next.remove(weekday);
              }
              onChanged(next);
            },
          ),
      ],
    );
  }
}
