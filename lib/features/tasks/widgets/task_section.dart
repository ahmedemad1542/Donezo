import 'package:flutter/material.dart';
import 'package:daily_tasks/core/widgets/section_header.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';
import 'package:daily_tasks/features/tasks/widgets/task_tile.dart';

class TaskSection extends StatelessWidget {
  const TaskSection({
    super.key,
    required this.title,
    required this.tasks,
    required this.status,
    this.onToggle,
    this.onEdit,
    this.onDelete,
  });

  final String title;
  final List<DailyTask> tasks;
  final DayStatus status;
  final void Function(DailyTask task, bool completed)? onToggle;
  final ValueChanged<DailyTask>? onEdit;
  final ValueChanged<DailyTask>? onDelete;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: '$title (${tasks.length})'),
        for (final task in tasks)
          TaskTile(
            key: ValueKey(task.id),
            task: task,
            status: status,
            onToggle: onToggle == null
                ? null
                : (completed) => onToggle!(task, completed),
            onEdit: onEdit == null ? null : () => onEdit!(task),
            onDelete: onDelete == null ? null : () => onDelete!(task),
          ),
      ],
    );
  }
}
