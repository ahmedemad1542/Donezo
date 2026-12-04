import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/widgets/day_status_chip.dart';

class DayHeader extends StatelessWidget {
  const DayHeader({super.key, required this.plan, this.isPast = false});

  final DayPlan plan;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final date = DateKeys.toDate(plan.dateKey);

    return Row(
      children: [
        Expanded(
          child: Text(
            DateLabels.longDate(date),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        SizedBox(width: AppSpacing.sm.s),
        DayStatusChip(status: plan.status, isPast: isPast),
      ],
    );
  }
}
