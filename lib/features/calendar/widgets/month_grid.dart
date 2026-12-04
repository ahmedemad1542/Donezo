import 'package:flutter/material.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/calendar/model/month_summary.dart';
import 'package:daily_tasks/features/calendar/widgets/calendar_day_cell.dart';

class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.focusedMonth,
    required this.month,
    required this.selectedDateKey,
    required this.todayKey,
    required this.onSelect,
  });

  final DateTime focusedMonth;
  final MonthSummary month;
  final String selectedDateKey;
  final String todayKey;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(focusedMonth.year, focusedMonth.month);
    final leading = first.weekday - 1;
    final daysInMonth = DateTime(first.year, first.month + 1, 0).day;
    final rows = ((leading + daysInMonth) / 7).ceil();

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      childAspectRatio: 1.05,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var index = 0; index < rows * 7; index++)
          _buildCell(first, index - leading + 1, daysInMonth),
      ],
    );
  }

  Widget _buildCell(DateTime first, int dayNumber, int daysInMonth) {
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox.shrink();
    }
    final date = DateTime(first.year, first.month, dayNumber);
    final key = DateKeys.fromDate(date);

    return CalendarDayCell(
      key: ValueKey<String>('day-$key'),
      date: date,
      indicator: month.indicatorFor(key),
      isFinished: month.isFinished(key),
      isToday: key == todayKey,
      isSelected: key == selectedDateKey,
      onTap: () => onSelect(date),
    );
  }
}
