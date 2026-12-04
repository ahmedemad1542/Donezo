import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/core/utils/id_generator.dart';
import 'package:daily_tasks/features/tasks/model/recurrence_type.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task_input.dart';
import 'package:daily_tasks/features/tasks/model/task_limits.dart';
import 'package:daily_tasks/features/tasks/repository/recurring_task_repository.dart';
import 'package:daily_tasks/features/tasks/states/recurring_tasks_state.dart';

class RecurringTasksCubit extends Cubit<RecurringTasksState> {
  RecurringTasksCubit(this._repository, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        super(const RecurringTasksLoading());

  static const String _saveError =
      'Could not save your changes. Please try again.';

  final RecurringTaskRepository _repository;
  final DateTime Function() _clock;

  Future<void> load() async {
    try {
      final tasks = await _repository.getAll();
      if (!isClosed) emit(RecurringTasksLoaded(tasks));
    } on Object {
      if (!isClosed) {
        emit(const RecurringTasksFailure('Could not load recurring tasks.'));
      }
    }
  }

  RecurringTask? findById(String id) {
    final current = state;
    if (current is! RecurringTasksLoaded) return null;
    for (final task in current.tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  Future<String?> save(RecurringTaskInput input, {String? editingId}) async {
    final error = _validate(input);
    if (error != null) return error;

    try {
      final notFound = await _persist(input, editingId);
      if (notFound != null) return notFound;
    } on Object {
      return _saveError;
    }
    await load();
    return null;
  }

  Future<void> setActive(String id, {required bool active}) {
    return _mutate(() async {
      final existing = await _repository.getById(id);
      if (existing == null || existing.isActive == active) return;
      await _repository.save(existing.copyWith(isActive: active));
    });
  }

  Future<void> delete(String id) => _mutate(() => _repository.delete(id));

  Future<String?> _persist(RecurringTaskInput input, String? editingId) async {
    final weekdays = input.recurrenceType == RecurrenceType.weekly
        ? (input.weekdays.toList()..sort())
        : <int>[];
    final startDate = DateKeys.dateOnly(input.startDate);
    final inputEnd = input.endDate;
    final endDate = inputEnd == null ? null : DateKeys.dateOnly(inputEnd);
    final title = input.title.trim();
    final notes = input.notes.trim();

    if (editingId == null) {
      await _repository.save(
        RecurringTask(
          id: IdGenerator.next(),
          title: title,
          notes: notes,
          recurrenceType: input.recurrenceType,
          weekdays: weekdays,
          startDate: startDate,
          endDate: endDate,
          createdAt: _clock(),
        ),
      );
      return null;
    }

    final existing = await _repository.getById(editingId);
    if (existing == null) return 'This recurring task no longer exists.';
    await _repository.save(
      existing.copyWith(
        title: title,
        notes: notes,
        recurrenceType: input.recurrenceType,
        weekdays: weekdays,
        startDate: startDate,
        endDate: endDate,
        clearEndDate: endDate == null,
      ),
    );
    return null;
  }

  Future<void> _mutate(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      final current = state;
      if (!isClosed && current is RecurringTasksLoaded) {
        emit(RecurringTasksLoaded(current.tasks, message: _saveError));
      }
      return;
    }
    await load();
  }

  String? _validate(RecurringTaskInput input) {
    final title = input.title.trim();
    if (title.isEmpty) return 'Enter a title.';
    if (title.length > TaskLimits.titleMaxLength) {
      return 'Keep the title under ${TaskLimits.titleMaxLength} characters.';
    }
    if (input.notes.trim().length > TaskLimits.notesMaxLength) {
      return 'Keep the notes under ${TaskLimits.notesMaxLength} characters.';
    }
    if (input.recurrenceType == RecurrenceType.weekly &&
        input.weekdays.isEmpty) {
      return 'Select at least one weekday.';
    }
    final end = input.endDate;
    if (end != null &&
        DateKeys.dateOnly(end).isBefore(DateKeys.dateOnly(input.startDate))) {
      return 'The end date cannot be before the start date.';
    }
    return null;
  }
}
