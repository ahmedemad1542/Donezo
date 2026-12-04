import 'package:daily_tasks/features/tasks/model/daily_record.dart';

abstract interface class DailyRecordRepository {
  Stream<void> get changes;
  Future<DailyRecord?> getByDate(String dateKey);
  Future<List<DailyRecord>> getRange(String fromDateKey, String toDateKey);
  Future<List<DailyRecord>> getUnfinishedBefore(String dateKey);
  Future<void> save(DailyRecord record);
}
