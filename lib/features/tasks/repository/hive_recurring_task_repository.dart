import 'package:hive/hive.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';
import 'package:daily_tasks/features/tasks/repository/recurring_task_repository.dart';

class HiveRecurringTaskRepository implements RecurringTaskRepository {
  HiveRecurringTaskRepository(this._box);

  final Box<RecurringTask> _box;

  @override
  Stream<void> get changes => _box.watch().map((_) {});

  @override
  Future<List<RecurringTask>> getAll() async {
    final tasks = _box.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return tasks;
  }

  @override
  Future<RecurringTask?> getById(String id) async => _box.get(id);

  @override
  Future<void> save(RecurringTask task) => _box.put(task.id, task);

  @override
  Future<void> delete(String id) => _box.delete(id);
}
