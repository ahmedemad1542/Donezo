import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';

sealed class RecurringTasksState extends Equatable {
  const RecurringTasksState();
}

final class RecurringTasksLoading extends RecurringTasksState {
  const RecurringTasksLoading();

  @override
  List<Object?> get props => const [];
}

final class RecurringTasksLoaded extends RecurringTasksState {
  const RecurringTasksLoaded(this.tasks, {this.message});

  final List<RecurringTask> tasks;
  final String? message;

  List<RecurringTask> get activeTasks =>
      tasks.where((task) => task.isActive).toList();

  List<RecurringTask> get inactiveTasks =>
      tasks.where((task) => !task.isActive).toList();

  @override
  List<Object?> get props => [tasks, message];
}

final class RecurringTasksFailure extends RecurringTasksState {
  const RecurringTasksFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
