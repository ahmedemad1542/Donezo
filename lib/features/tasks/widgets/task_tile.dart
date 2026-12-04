import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/widgets/app_card.dart';
import 'package:daily_tasks/core/widgets/edit_delete_menu.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';
import 'package:daily_tasks/features/tasks/widgets/completion_indicator.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.status,
    this.onToggle,
    this.onEdit,
    this.onDelete,
  });

  final DailyTask task;
  final DayStatus status;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final showCompleted = task.isCompleted && status != DayStatus.planning;
    final editHandler = onEdit;
    final deleteHandler = onDelete;

    return AppCard(
      margin: EdgeInsets.only(bottom: AppSpacing.sm.s),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md.s,
        vertical: AppSpacing.sm.s,
      ),
      color: showCompleted
          ? AppColors.completed.withValues(alpha: 0.12)
          : null,
      onTap: _onTap,
      child: Row(
        children: [
          _buildLeading(),
          SizedBox(width: AppSpacing.md.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: (textTheme.bodyLarge ?? const TextStyle()).copyWith(
                    decoration:
                        showCompleted ? TextDecoration.lineThrough : null,
                    color: showCompleted
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurface,
                  ),
                  child: Text(task.title),
                ),
                if (task.notes.isNotEmpty)
                  Text(
                    task.notes,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (task.isFromTemplate)
                  Padding(
                    padding: EdgeInsets.only(top: AppSpacing.xs.s),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.repeat,
                          size: 12.s,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        SizedBox(width: AppSpacing.xs.s),
                        Text(
                          'Recurring',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (status == DayStatus.planning &&
              editHandler != null &&
              deleteHandler != null)
            EditDeleteMenu(onEdit: editHandler, onDelete: deleteHandler),
        ],
      ),
    );
  }

  VoidCallback? get _onTap {
    final toggle = onToggle;
    return switch (status) {
      DayStatus.planning => onEdit,
      DayStatus.active =>
        toggle == null ? null : () => toggle(!task.isCompleted),
      DayStatus.finished => null,
    };
  }

  Widget _buildLeading() {
    final toggle = onToggle;
    if (status == DayStatus.active && toggle != null) {
      return Checkbox(
        value: task.isCompleted,
        shape: const CircleBorder(),
        activeColor: AppColors.completed,
        onChanged: (value) => toggle(value ?? false),
      );
    }
    if (status == DayStatus.planning && onEdit != null) {
      return const Icon(Icons.radio_button_unchecked);
    }
    return CompletionIndicator(isCompleted: task.isCompleted);
  }
}
