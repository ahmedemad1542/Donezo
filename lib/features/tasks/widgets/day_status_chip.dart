import 'package:flutter/material.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';

class DayStatusChip extends StatelessWidget {
  const DayStatusChip({super.key, required this.status, this.isPast = false});

  final DayStatus status;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (label, color) = switch (status) {
      DayStatus.planning => (
          isPast ? 'Plan not started' : 'Planning',
          colorScheme.onSurfaceVariant,
        ),
      DayStatus.active => (
          isPast ? 'Not finished' : 'In progress',
          isPast ? colorScheme.tertiary : colorScheme.primary,
        ),
      DayStatus.finished => ('Finished', AppColors.completed),
    };

    return Chip(
      label: Text(label),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
      side: BorderSide(color: color),
      backgroundColor: Colors.transparent,
      visualDensity: VisualDensity.compact,
    );
  }
}
