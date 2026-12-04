import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/features/calendar/model/day_timing.dart';
import 'package:daily_tasks/features/calendar/widgets/unfinished_notice.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/widgets/day_header.dart';
import 'package:daily_tasks/features/tasks/widgets/day_progress_card.dart';
import 'package:daily_tasks/features/tasks/widgets/task_section.dart';

class DayHistoryContent extends StatelessWidget {
  const DayHistoryContent({
    super.key,
    required this.plan,
    required this.timing,
  });

  final DayPlan plan;
  final DayTiming timing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DayHeader(plan: plan, isPast: timing == DayTiming.past),
        SizedBox(height: AppSpacing.md.s),
        if (!plan.isFinished) ...[
          UnfinishedNotice(status: plan.status, timing: timing),
          SizedBox(height: AppSpacing.md.s),
        ],
        DayProgressCard(plan: plan),
        TaskSection(
          title: 'Completed',
          tasks: plan.completedTasks,
          status: plan.status,
        ),
        TaskSection(
          title: 'Incomplete',
          tasks: plan.unfinishedTasks,
          status: plan.status,
        ),
      ],
    );
  }
}
