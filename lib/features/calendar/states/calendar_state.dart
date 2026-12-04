import 'package:equatable/equatable.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/calendar/model/calendar_bounds.dart';
import 'package:daily_tasks/features/calendar/model/day_timing.dart';
import 'package:daily_tasks/features/calendar/model/month_summary.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';

sealed class CalendarState extends Equatable {
  const CalendarState();
}

final class CalendarLoading extends CalendarState {
  const CalendarLoading();

  @override
  List<Object?> get props => const [];
}

final class CalendarFailure extends CalendarState {
  const CalendarFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class CalendarReady extends CalendarState {
  const CalendarReady({
    required this.focusedMonth,
    required this.selectedDateKey,
    required this.todayKey,
    required this.month,
    required this.detail,
    required this.isForward,
  });

  final DateTime focusedMonth;
  final String selectedDateKey;
  final String todayKey;
  final MonthSummary month;
  final DayPlan? detail;
  final bool isForward;

  DateTime get selectedDate => DateKeys.toDate(selectedDateKey);

  DayTiming get selectedTiming {
    final comparison = selectedDateKey.compareTo(todayKey);
    if (comparison < 0) return DayTiming.past;
    if (comparison > 0) return DayTiming.future;
    return DayTiming.today;
  }

  bool get canGoPrevious => focusedMonth.isAfter(
        DateTime(CalendarBounds.first.year, CalendarBounds.first.month),
      );

  bool get canGoNext => focusedMonth.isBefore(
        DateTime(CalendarBounds.last.year, CalendarBounds.last.month),
      );

  @override
  List<Object?> get props => [
        focusedMonth,
        selectedDateKey,
        todayKey,
        month,
        detail,
        isForward,
      ];
}
