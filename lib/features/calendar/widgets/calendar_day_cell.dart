import 'package:flutter/material.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/features/calendar/model/day_indicator.dart';
import 'package:daily_tasks/features/calendar/widgets/day_marker.dart';

class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    super.key,
    required this.date,
    required this.indicator,
    required this.isFinished,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime date;
  final DayIndicator indicator;
  final bool isFinished;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textColor = isSelected
        ? colorScheme.onPrimaryContainer
        : isToday
            ? colorScheme.primary
            : colorScheme.onSurface;

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: _semanticLabel,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: isSelected ? colorScheme.primaryContainer : null,
            border: isSelected
                ? Border.all(color: colorScheme.primary, width: 2)
                : isToday
                    ? Border.all(color: colorScheme.primary, width: 1.5)
                    : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: textColor,
                      fontWeight: isToday || isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
              ),
              const SizedBox(height: 4),
              DayMarker(indicator: indicator, isFinished: isFinished),
            ],
          ),
        ),
      ),
    );
  }

  String get _semanticLabel {
    final status = switch (indicator) {
      DayIndicator.completed => 'all tasks completed',
      DayIndicator.partial => 'some tasks completed',
      DayIndicator.none => 'no tasks completed',
      DayIndicator.noPlan => 'no saved plan',
    };
    final parts = [
      DateLabels.longDate(date),
      if (isToday) 'today',
      status,
      if (indicator != DayIndicator.noPlan && !isFinished) 'not finished',
    ];
    return parts.join(', ');
  }
}
