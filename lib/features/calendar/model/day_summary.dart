import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/calendar/model/day_indicator.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';

class DaySummary extends Equatable {
  const DaySummary({
    required this.dateKey,
    required this.status,
    required this.totalCount,
    required this.completedCount,
  });

  factory DaySummary.fromPlan(DayPlan plan) {
    return DaySummary(
      dateKey: plan.dateKey,
      status: plan.status,
      totalCount: plan.totalCount,
      completedCount: plan.completedCount,
    );
  }

  final String dateKey;
  final DayStatus status;
  final int totalCount;
  final int completedCount;

  bool get isFinished => status == DayStatus.finished;

  double get progress => totalCount == 0 ? 0 : completedCount / totalCount;

  int get percentage => (progress * 100).round();

  DayIndicator get indicator {
    if (totalCount == 0 || status == DayStatus.planning) {
      return DayIndicator.noPlan;
    }
    if (completedCount == totalCount) return DayIndicator.completed;
    if (completedCount == 0) return DayIndicator.none;
    return DayIndicator.partial;
  }

  @override
  List<Object?> get props => [dateKey, status, totalCount, completedCount];
}
