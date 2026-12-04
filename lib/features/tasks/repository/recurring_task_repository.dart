import 'package:daily_tasks/features/tasks/model/recurring_task.dart';

abstract interface class RecurringTaskRepository {
  Stream<void> get changes;
  Future<List<RecurringTask>> getAll();
  Future<RecurringTask?> getById(String id);
  Future<void> save(RecurringTask task);
  Future<void> delete(String id);
}
