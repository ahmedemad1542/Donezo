import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/widgets/content_width.dart';
import 'package:daily_tasks/core/widgets/feature_placeholder.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';
import 'package:daily_tasks/features/tasks/widgets/day_action_bar.dart';
import 'package:daily_tasks/features/tasks/widgets/day_header.dart';
import 'package:daily_tasks/features/tasks/widgets/day_progress_card.dart';
import 'package:daily_tasks/features/tasks/widgets/task_section.dart';

class TodayView extends StatelessWidget {
  const TodayView({
    super.key,
    required this.plan,
    required this.onAddTask,
    required this.onEditTask,
    required this.onDeleteTask,
    required this.onToggleTask,
    required this.onStart,
    required this.onFinish,
  });

  final DayPlan plan;
  final VoidCallback onAddTask;
  final ValueChanged<DailyTask> onEditTask;
  final ValueChanged<DailyTask> onDeleteTask;
  final void Function(DailyTask task, bool completed) onToggleTask;
  final VoidCallback onStart;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return ContentWidth(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg.s,
                AppSpacing.sm.s,
                AppSpacing.lg.s,
                AppSpacing.lg.s,
              ),
              children: [
                DayHeader(plan: plan),
                SizedBox(height: AppSpacing.md.s),
                DayProgressCard(plan: plan),
                ..._sections(),
              ],
            ),
          ),
          DayActionBar(plan: plan, onStart: onStart, onFinish: onFinish),
        ],
      ),
    );
  }

  List<Widget> _sections() {
    switch (plan.status) {
      case DayStatus.finished:
        return [
          TaskSection(
            title: 'Completed',
            tasks: plan.completedTasks,
            status: plan.status,
          ),
          TaskSection(
            title: 'Unfinished',
            tasks: plan.unfinishedTasks,
            status: plan.status,
          ),
        ];
      case DayStatus.active:
        return [
          TaskSection(
            title: 'Tasks',
            tasks: plan.tasks,
            status: plan.status,
            onToggle: onToggleTask,
          ),
        ];
      case DayStatus.planning:
        if (plan.tasks.isEmpty) {
          return [
            SizedBox(
              height: 260.s,
              child: FeaturePlaceholder(
                icon: Icons.checklist,
                title: 'No tasks planned yet',
                message:
                    'Recurring tasks appear here automatically. Add a task to '
                    'plan your day.',
                actionLabel: 'Add task',
                onAction: onAddTask,
              ),
            ),
          ];
        }
        return [
          TaskSection(
            title: 'Tasks',
            tasks: plan.tasks,
            status: plan.status,
            onEdit: onEditTask,
            onDelete: onDeleteTask,
          ),
          SizedBox(height: AppSpacing.sm.s),
          OutlinedButton.icon(
            onPressed: onAddTask,
            icon: const Icon(Icons.add),
            label: const Text('Add task'),
          ),
        ];
    }
  }
}
