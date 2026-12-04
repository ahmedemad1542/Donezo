import 'package:hive/hive.dart';
import 'package:daily_tasks/features/tasks/model/daily_record.dart';
import 'package:daily_tasks/features/tasks/repository/daily_record_repository.dart';

class HiveDailyRecordRepository implements DailyRecordRepository {
  HiveDailyRecordRepository(this._box);

  final Box<DailyRecord> _box;

  @override
  Stream<void> get changes => _box.watch().map((_) {});

  @override
  Future<DailyRecord?> getByDate(String dateKey) async => _box.get(dateKey);

  @override
  Future<List<DailyRecord>> getRange(
    String fromDateKey,
    String toDateKey,
  ) async {
    final records = _box.values
        .where(
          (record) =>
              record.dateKey.compareTo(fromDateKey) >= 0 &&
              record.dateKey.compareTo(toDateKey) <= 0,
        )
        .toList()
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));
    return records;
  }

  @override
  Future<List<DailyRecord>> getUnfinishedBefore(String dateKey) async {
    final records = _box.values
        .where(
          (record) =>
              record.finishedAt == null && record.dateKey.compareTo(dateKey) < 0,
        )
        .toList()
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));
    return records;
  }

  @override
  Future<void> save(DailyRecord record) => _box.put(record.dateKey, record);
}
