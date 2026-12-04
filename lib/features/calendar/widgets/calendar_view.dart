import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/breakpoints.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/widgets/app_card.dart';
import 'package:daily_tasks/features/calendar/states/calendar_state.dart';
import 'package:daily_tasks/features/calendar/widgets/calendar_panel.dart';
import 'package:daily_tasks/features/calendar/widgets/day_history_panel.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({
    super.key,
    required this.state,
    required this.onPrevious,
    required this.onNext,
    required this.onPickMonthYear,
    required this.onSelectDate,
  });

  static const double _calendarMaxWidth = 560;

  final CalendarReady state;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPickMonthYear;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final calendar = AppCard(
      padding: EdgeInsets.all(AppSpacing.md.s),
      child: CalendarPanel(
        state: state,
        onPrevious: onPrevious,
        onNext: onNext,
        onPickMonthYear: onPickMonthYear,
        onSelectDate: onSelectDate,
      ),
    );
    final history = DayHistoryPanel(state: state);

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = EdgeInsets.all(AppSpacing.lg.s);

        if (constraints.maxWidth >= Breakpoints.tablet) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: ListView(
                  padding: padding,
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: _calendarMaxWidth,
                        ),
                        child: calendar,
                      ),
                    ),
                  ],
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                flex: 4,
                child: ListView(padding: padding, children: [history]),
              ),
            ],
          );
        }

        return ListView(
          padding: padding,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: Breakpoints.contentMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    calendar,
                    SizedBox(height: AppSpacing.lg.s),
                    history,
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
