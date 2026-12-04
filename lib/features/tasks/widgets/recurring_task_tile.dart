import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/core/widgets/app_card.dart';
import 'package:daily_tasks/core/widgets/edit_delete_menu.dart';
import 'package:daily_tasks/features/tasks/model/recurrence_type.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';

class RecurringTaskTile extends StatelessWidget {
  const RecurringTaskTile({
    super.key,
    required this.task,
    required this.onToggleActive,
    required this.onEdit,
    required this.onDelete,
  });

  final RecurringTask task;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      margin: EdgeInsets.only(bottom: AppSpacing.sm.s),
      padding: EdgeInsets.only(
        left: AppSpacing.lg.s,
        right: AppSpacing.xs.s,
        top: AppSpacing.xs.s,
        bottom: AppSpacing.xs.s,
      ),
      onTap: onEdit,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: textTheme.bodyLarge?.copyWith(
                    color: task.isActive
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  _subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: task.isActive, onChanged: onToggleActive),
          EditDeleteMenu(onEdit: onEdit, onDelete: onDelete),
        ],
      ),
    );
  }

  String get _subtitle {
    final repeat = task.recurrenceType == RecurrenceType.daily
        ? 'Every day'
        : ([...task.weekdays]..sort()).map(DateLabels.weekdayShort).join(', ');
    final end = task.endDate;
    return end == null ? repeat : '$repeat - until ${DateLabels.shortDate(end)}';
  }
}
