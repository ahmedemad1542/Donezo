import 'package:flutter/material.dart';
import 'package:daily_tasks/features/calendar/model/month_summary.dart';
import 'package:daily_tasks/features/calendar/states/calendar_state.dart';
import 'package:daily_tasks/features/calendar/widgets/calendar_legend.dart';
import 'package:daily_tasks/features/calendar/widgets/calendar_month_header.dart';
import 'package:daily_tasks/features/calendar/widgets/month_grid.dart';
import 'package:daily_tasks/features/calendar/widgets/weekday_header_row.dart';

class CalendarPanel extends StatelessWidget {
  const CalendarPanel({
    super.key,
    required this.state,
    required this.onPrevious,
    required this.onNext,
    required this.onPickMonthYear,
    required this.onSelectDate,
  });

  static const double _swipeVelocity = 250;

  final CalendarReady state;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPickMonthYear;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final focused = state.focusedMonth;
    final monthKey = ValueKey<String>(
      MonthSummary.keyFor(focused.year, focused.month),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalendarMonthHeader(
          month: focused,
          canGoPrevious: state.canGoPrevious,
          canGoNext: state.canGoNext,
          onPrevious: onPrevious,
          onNext: onNext,
          onTitleTap: onPickMonthYear,
        ),
        const WeekdayHeaderRow(),
        const SizedBox(height: 4),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: _onDragEnd,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              layoutBuilder: _topAlignedLayout,
              transitionBuilder: (child, animation) =>
                  _slideFade(child, animation, monthKey),
              child: MonthGrid(
                key: monthKey,
                focusedMonth: focused,
                month: state.month,
                selectedDateKey: state.selectedDateKey,
                todayKey: state.todayKey,
                onSelect: onSelectDate,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const CalendarLegend(),
      ],
    );
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -_swipeVelocity && state.canGoNext) {
      onNext();
    } else if (velocity > _swipeVelocity && state.canGoPrevious) {
      onPrevious();
    }
  }

  Widget _slideFade(
    Widget child,
    Animation<double> animation,
    ValueKey<String> currentKey,
  ) {
    final isIncoming = child.key == currentKey;
    final begin = Offset(state.isForward == isIncoming ? 0.12 : -0.12, 0);

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(begin: begin, end: Offset.zero)
            .animate(animation),
        child: child,
      ),
    );
  }

  static Widget _topAlignedLayout(
    Widget? current,
    List<Widget> previous,
  ) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [...previous, if (current != null) current],
    );
  }
}
