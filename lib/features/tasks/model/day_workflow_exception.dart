import 'package:daily_tasks/features/tasks/model/task_limits.dart';

enum DayWorkflowError {
  dayNotFound,
  taskNotFound,
  emptyTitle,
  titleTooLong,
  notesTooLong,
  noTasks,
  structureLocked,
  dayNotStarted,
  dayAlreadyStarted,
  dayAlreadyFinished,
}

class DayWorkflowException implements Exception {
  const DayWorkflowException(this.error);

  final DayWorkflowError error;

  String get message => switch (error) {
        DayWorkflowError.dayNotFound => 'This day could not be found.',
        DayWorkflowError.taskNotFound => 'This task could not be found.',
        DayWorkflowError.emptyTitle => 'Enter a title for the task.',
        DayWorkflowError.titleTooLong =>
          'Keep the title under ${TaskLimits.titleMaxLength} characters.',
        DayWorkflowError.notesTooLong =>
          'Keep the notes under ${TaskLimits.notesMaxLength} characters.',
        DayWorkflowError.noTasks => 'Add at least one task to start the day.',
        DayWorkflowError.structureLocked =>
          'The task list is locked once the day has started.',
        DayWorkflowError.dayNotStarted => 'Start the day first.',
        DayWorkflowError.dayAlreadyStarted => 'This day has already started.',
        DayWorkflowError.dayAlreadyFinished =>
          'This day has already been finished.',
      };

  @override
  String toString() => 'DayWorkflowException(${error.name})';
}
