import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tasks/core/widgets/error_retry_view.dart';
import 'package:daily_tasks/core/widgets/loading_view.dart';
import 'package:daily_tasks/features/calendar/cubit/calendar_cubit.dart';
import 'package:daily_tasks/features/calendar/states/calendar_state.dart';
import 'package:daily_tasks/features/calendar/widgets/calendar_view.dart';
import 'package:daily_tasks/features/calendar/widgets/month_year_picker.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  Future<void> _pickMonthYear(
    BuildContext context,
    CalendarReady state,
  ) async {
    final cubit = context.read<CalendarCubit>();
    final picked = await showMonthYearPicker(
      context,
      initial: state.focusedMonth,
    );
    if (picked != null) await cubit.goToMonth(picked);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CalendarCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today_outlined),
            tooltip: 'Go to today',
            onPressed: cubit.goToToday,
          ),
        ],
      ),
      body: BlocBuilder<CalendarCubit, CalendarState>(
        builder: (context, state) {
          return switch (state) {
            CalendarLoading() => const LoadingView(),
            CalendarFailure(:final message) => ErrorRetryView(
                message: message,
                onRetry: cubit.load,
              ),
            final CalendarReady ready => CalendarView(
                state: ready,
                onPrevious: cubit.goToPreviousMonth,
                onNext: cubit.goToNextMonth,
                onPickMonthYear: () => _pickMonthYear(context, ready),
                onSelectDate: cubit.selectDate,
              ),
          };
        },
      ),
    );
  }
}
