import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tasks/core/widgets/error_retry_view.dart';
import 'package:daily_tasks/core/widgets/loading_view.dart';
import 'package:daily_tasks/features/statistics/cubit/statistics_cubit.dart';
import 'package:daily_tasks/features/statistics/states/statistics_state.dart';
import 'package:daily_tasks/features/statistics/widgets/statistics_view.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StatisticsCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: BlocBuilder<StatisticsCubit, StatisticsState>(
        builder: (context, state) {
          return switch (state) {
            StatisticsLoading() => const LoadingView(),
            StatisticsFailure(:final message) => ErrorRetryView(
                message: message,
                onRetry: cubit.load,
              ),
            final StatisticsReady ready => StatisticsView(
                state: ready,
                onPeriodTypeChanged: cubit.setPeriodType,
                onPrevious: cubit.goToPrevious,
                onNext: cubit.goToNext,
                onCurrent: cubit.goToCurrent,
                onMetricChanged: cubit.setTaskMetric,
              ),
          };
        },
      ),
    );
  }
}
