import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_inputs.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/task_limits.dart';

typedef TaskDraft = ({String title, String notes});

Future<TaskDraft?> showTaskEditorSheet(
  BuildContext context, {
  DailyTask? task,
}) {
  return showModalBottomSheet<TaskDraft>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _TaskEditorSheet(task: task),
  );
}

class _TaskEditorSheet extends StatefulWidget {
  const _TaskEditorSheet({this.task});

  final DailyTask? task;

  @override
  State<_TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<_TaskEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _notesController = TextEditingController(text: widget.task?.notes ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context).pop((
      title: title,
      notes: _notesController.text.trim(),
    ),);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg.s,
          0,
          AppSpacing.lg.s,
          MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg.s,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit task' : 'Add task',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: AppSpacing.lg.s),
              TextField(
                controller: _titleController,
                autofocus: true,
                maxLength: TaskLimits.titleMaxLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: appInputDecoration(context, label: 'Title'),
              ),
              SizedBox(height: AppSpacing.md.s),
              TextField(
                controller: _notesController,
                maxLength: TaskLimits.notesMaxLength,
                textCapitalization: TextCapitalization.sentences,
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: appInputDecoration(
                  context,
                  label: 'Notes (optional)',
                ),
              ),
              SizedBox(height: AppSpacing.lg.s),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _titleController,
                builder: (context, value, _) {
                  return FilledButton(
                    onPressed: value.text.trim().isEmpty ? null : _submit,
                    child: Text(isEditing ? 'Save changes' : 'Add task'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
