import 'package:daily_tasks/features/tasks/model/daily_task.dart';

abstract interface class DailyTaskRepository {
  Stream<void> get changes;
  Future<List<DailyTask>> getByDate(String dateKey);
  Future<List<DailyTask>> getRange(String fromDateKey, String toDateKey);
  Future<DailyTask?> getById(String id);
  Future<void> save(DailyTask task);
  Future<void> saveAll(List<DailyTask> tasks);
  Future<void> delete(String id);
}
