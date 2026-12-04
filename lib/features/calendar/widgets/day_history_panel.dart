import 'package:flutter/material.dart';
import 'package:daily_tasks/features/calendar/states/calendar_state.dart';
import 'package:daily_tasks/features/calendar/widgets/day_empty_state.dart';
import 'package:daily_tasks/features/calendar/widgets/day_history_content.dart';

class DayHistoryPanel extends StatelessWidget {
  const DayHistoryPanel({super.key, required this.state});

  final CalendarReady state;

  @override
  Widget build(BuildContext context) {
    final plan = state.detail;
    final timing = state.selectedTiming;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOut,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: plan != null && plan.tasks.isNotEmpty
          ? DayHistoryContent(
              key: ValueKey<String>('day-${state.selectedDateKey}'),
              plan: plan,
              timing: timing,
            )
          : DayEmptyState(
              key: ValueKey<String>('empty-${state.selectedDateKey}'),
              timing: timing,
              hadEmptyRecord: plan != null,
            ),
    );
  }
}
