import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/tasks/model/daily_record.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';

class DayPlan extends Equatable {
  const DayPlan({required this.record, required this.tasks});

  final DailyRecord record;
  final List<DailyTask> tasks;

  String get dateKey => record.dateKey;
  DayStatus get status => record.status;

  bool get canEditStructure => status == DayStatus.planning;
  bool get canToggleCompletion => status == DayStatus.active;
  bool get isFinished => status == DayStatus.finished;

  int get totalCount => tasks.length;
  List<DailyTask> get completedTasks =>
      tasks.where((task) => task.isCompleted).toList();
  List<DailyTask> get unfinishedTasks =>
      tasks.where((task) => !task.isCompleted).toList();
  int get completedCount => completedTasks.length;
  int get remainingCount => totalCount - completedCount;

  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;
  int get percentage => (progress * 100).round();

  @override
  List<Object?> get props => [record, tasks];
}
