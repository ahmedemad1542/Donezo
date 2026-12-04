import 'package:flutter/material.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';

class TaskCountsRow extends StatelessWidget {
  const TaskCountsRow({
    super.key,
    required this.completed,
    required this.remaining,
    required this.total,
  });

  final int completed;
  final int remaining;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CountStat(
            value: completed,
            label: 'Completed',
            color: AppColors.completed,
          ),
        ),
        Expanded(child: _CountStat(value: remaining, label: 'Remaining')),
        Expanded(child: _CountStat(value: total, label: 'Total')),
      ],
    );
  }
}

class _CountStat extends StatelessWidget {
  const _CountStat({required this.value, required this.label, this.color});

  final int value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(
          '$value',
          style: textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
