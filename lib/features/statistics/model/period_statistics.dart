import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/statistics/model/day_slot.dart';
import 'package:daily_tasks/features/statistics/model/day_stat.dart';
import 'package:daily_tasks/features/statistics/model/stats_period.dart';
import 'package:daily_tasks/features/statistics/model/task_stat.dart';

class PeriodStatistics extends Equatable {
  const PeriodStatistics({
    required this.period,
    required this.days,
    required this.slots,
    required this.ranking,
    required this.bestDays,
    required this.tasks,
    required this.inProgressDays,
  });

  final StatsPeriod period;
  final List<DayStat> days;
  final List<DaySlot> slots;
  final List<DayStat> ranking;
  final List<DayStat> bestDays;
  final List<TaskStat> tasks;
  final int inProgressDays;

  bool get hasData => days.isNotEmpty;

  int get totalTasks => days.fold(0, (sum, day) => sum + day.total);
  int get totalCompleted => days.fold(0, (sum, day) => sum + day.completed);
  int get totalIncomplete => totalTasks - totalCompleted;

  double? get averageDailyCompletion {
    if (days.isEmpty) return null;
    return days.fold<double>(0, (sum, day) => sum + day.rate) / days.length;
  }

  double? get overallProductivity {
    final total = totalTasks;
    return total == 0 ? null : totalCompleted / total;
  }

  int? get averageDailyPercentage {
    final value = averageDailyCompletion;
    return value == null ? null : (value * 100).round();
  }

  int? get overallPercentage {
    final value = overallProductivity;
    return value == null ? null : (value * 100).round();
  }

  DayStat? get mostProductiveDay => bestDays.isEmpty ? null : bestDays.first;

  @override
  List<Object?> get props => [
        period,
        days,
        slots,
        ranking,
        bestDays,
        tasks,
        inProgressDays,
      ];
}
