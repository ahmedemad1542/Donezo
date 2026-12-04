import 'package:daily_tasks/features/calendar/model/month_summary.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';

abstract interface class HistoryRepository {
  Stream<void> get changes;
  Future<MonthSummary> getMonth(int year, int month);
  Future<DayPlan?> getDay(String dateKey);
}
