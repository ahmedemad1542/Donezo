import 'package:hive/hive.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/repository/daily_task_repository.dart';

class HiveDailyTaskRepository implements DailyTaskRepository {
  HiveDailyTaskRepository(this._box);

  final Box<DailyTask> _box;

  @override
  Stream<void> get changes => _box.watch().map((_) {});

  @override
  Future<List<DailyTask>> getByDate(String dateKey) async {
    final tasks = _box.values.where((task) => task.dateKey == dateKey).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return tasks;
  }

  @override
  Future<List<DailyTask>> getRange(
    String fromDateKey,
    String toDateKey,
  ) async {
    final tasks = _box.values
        .where(
          (task) =>
              task.dateKey.compareTo(fromDateKey) >= 0 &&
              task.dateKey.compareTo(toDateKey) <= 0,
        )
        .toList()
      ..sort((a, b) {
        final byDate = a.dateKey.compareTo(b.dateKey);
        return byDate != 0 ? byDate : a.sortOrder.compareTo(b.sortOrder);
      });
    return tasks;
  }

  @override
  Future<DailyTask?> getById(String id) async => _box.get(id);

  @override
  Future<void> save(DailyTask task) => _box.put(task.id, task);

  @override
  Future<void> saveAll(List<DailyTask> tasks) =>
      _box.putAll({for (final task in tasks) task.id: task});

  @override
  Future<void> delete(String id) => _box.delete(id);
}
