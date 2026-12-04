import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_inputs.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/core/widgets/app_card.dart';
import 'package:daily_tasks/core/widgets/content_width.dart';
import 'package:daily_tasks/core/widgets/feature_placeholder.dart';
import 'package:daily_tasks/features/tasks/cubit/recurring_tasks_cubit.dart';
import 'package:daily_tasks/features/tasks/model/recurrence_type.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task_input.dart';
import 'package:daily_tasks/features/tasks/model/task_limits.dart';
import 'package:daily_tasks/features/tasks/widgets/date_field.dart';
import 'package:daily_tasks/features/tasks/widgets/weekday_selector.dart';

class RecurringTaskFormScreen extends StatefulWidget {
  const RecurringTaskFormScreen({super.key, this.taskId});

  final String? taskId;

  @override
  State<RecurringTaskFormScreen> createState() =>
      _RecurringTaskFormScreenState();
}

class _RecurringTaskFormScreenState extends State<RecurringTaskFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late RecurrenceType _type;
  late Set<int> _weekdays;
  late DateTime _startDate;
  DateTime? _endDate;
  RecurringTask? _existing;
  String? _error;
  bool _saving = false;

  bool get _isEditing => widget.taskId != null;

  @override
  void initState() {
    super.initState();
    final taskId = widget.taskId;
    final existing = taskId == null
        ? null
        : context.read<RecurringTasksCubit>().findById(taskId);
    _existing = existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _type = existing?.recurrenceType ?? RecurrenceType.daily;
    _weekdays = {...?existing?.weekdays};
    _startDate = existing?.startDate ?? DateKeys.dateOnly(DateTime.now());
    _endDate = existing?.endDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) {
    setState(() {
      _error = null;
      change();
    });
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) _update(() => _startDate = picked);
  }

  Future<void> _pickEndDate() async {
    final end = _endDate;
    final initial = end != null && !end.isBefore(_startDate) ? end : _startDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _startDate,
      lastDate: DateTime(2100),
    );
    if (picked != null) _update(() => _endDate = picked);
  }

  Future<void> _submit() async {
    if (_saving) return;
    final cubit = context.read<RecurringTasksCubit>();
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await cubit.save(
      RecurringTaskInput(
        title: _titleController.text,
        notes: _notesController.text,
        recurrenceType: _type,
        weekdays: _weekdays,
        startDate: _startDate,
        endDate: _endDate,
      ),
      editingId: widget.taskId,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (_isEditing && _existing == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit recurring task')),
        body: const FeaturePlaceholder(
          icon: Icons.search_off,
          message: 'This recurring task could not be found.',
        ),
      );
    }

    final error = _error;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit recurring task' : 'New recurring task'),
      ),
      body: ContentWidth(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.all(AppSpacing.lg.s),
          children: [
            TextField(
              controller: _titleController,
              maxLength: TaskLimits.titleMaxLength,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _update(() {}),
              decoration: appInputDecoration(context, label: 'Title'),
            ),
            SizedBox(height: AppSpacing.md.s),
            TextField(
              controller: _notesController,
              maxLength: TaskLimits.notesMaxLength,
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: 3,
              onChanged: (_) => _update(() {}),
              decoration: appInputDecoration(
                context,
                label: 'Notes (optional)',
              ),
            ),
            SizedBox(height: AppSpacing.xl.s),
            Text('Repeat', style: textTheme.titleSmall),
            SizedBox(height: AppSpacing.sm.s),
            SegmentedButton<RecurrenceType>(
              expandedInsets: EdgeInsets.zero,
              segments: const [
                ButtonSegment<RecurrenceType>(
                  value: RecurrenceType.daily,
                  label: Text('Every day'),
                ),
                ButtonSegment<RecurrenceType>(
                  value: RecurrenceType.weekly,
                  label: Text('Selected days'),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) =>
                  _update(() => _type = selection.first),
            ),
            if (_type == RecurrenceType.weekly) ...[
              SizedBox(height: AppSpacing.md.s),
              WeekdaySelector(
                selected: _weekdays,
                onChanged: (weekdays) => _update(() => _weekdays = weekdays),
              ),
            ],
            SizedBox(height: AppSpacing.lg.s),
            DateField(
              label: 'Start date',
              value: _startDate,
              onTap: _pickStartDate,
            ),
            SizedBox(height: AppSpacing.sm.s),
            DateField(
              label: 'End date (optional)',
              value: _endDate,
              emptyLabel: 'Never ends',
              onTap: _pickEndDate,
              onClear: () => _update(() => _endDate = null),
            ),
            if (_isEditing) ...[
              SizedBox(height: AppSpacing.lg.s),
              Text(
                'Changes apply to future days. Days that are already planned '
                'keep their tasks.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            SizedBox(height: AppSpacing.xl.s),
            if (error != null) ...[
              AppCard(
                color: colorScheme.errorContainer,
                outlined: false,
                padding: EdgeInsets.all(AppSpacing.md.s),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: colorScheme.onErrorContainer,
                    ),
                    SizedBox(width: AppSpacing.md.s),
                    Expanded(
                      child: Text(
                        error,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.md.s),
            ],
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(_isEditing ? 'Save changes' : 'Add recurring task'),
            ),
          ],
        ),
      ),
    );
  }
}
