import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/statistics/model/day_stat.dart';

class DaySlot extends Equatable {
  const DaySlot({required this.dateKey, this.stat});

  final String dateKey;
  final DayStat? stat;

  @override
  List<Object?> get props => [dateKey, stat];
}
