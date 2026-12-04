import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';

class DayActionBar extends StatelessWidget {
  const DayActionBar({
    super.key,
    required this.plan,
    required this.onStart,
    required this.onFinish,
  });

  final DayPlan plan;
  final VoidCallback onStart;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return switch (plan.status) {
      DayStatus.finished => const SizedBox.shrink(),
      DayStatus.planning => _bar(
          button: FilledButton.icon(
            onPressed: plan.tasks.isEmpty ? null : onStart,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Save & Start Day'),
          ),
          hint: plan.tasks.isEmpty
              ? Text(
                  'Add at least one task to start the day.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                )
              : null,
        ),
      DayStatus.active => _bar(
          button: FilledButton.icon(
            onPressed: onFinish,
            icon: const Icon(Icons.flag_outlined),
            label: const Text('Finish Day'),
          ),
        ),
    };
  }

  Widget _bar({required Widget button, Widget? hint}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg.s,
        AppSpacing.sm.s,
        AppSpacing.lg.s,
        AppSpacing.md.s,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hint != null) ...[hint, SizedBox(height: AppSpacing.sm.s)],
          SizedBox(width: double.infinity, child: button),
        ],
      ),
    );
  }
}
