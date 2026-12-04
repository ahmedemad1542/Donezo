import 'package:daily_tasks/features/tasks/model/day_plan.dart';

abstract interface class DayRepository {
  Stream<void> get templatesChanged;

  Future<DayPlan> loadDay(String dateKey);

  Future<DayPlan> addTask(
    String dateKey, {
    required String title,
    String notes = '',
  });

  Future<DayPlan> updateTask(
    String taskId, {
    required String title,
    String notes = '',
  });

  Future<DayPlan> deleteTask(String taskId);

  Future<DayPlan> startDay(String dateKey);

  Future<DayPlan> setTaskCompleted(String taskId, {required bool completed});

  Future<DayPlan> finishDay(String dateKey);
}
