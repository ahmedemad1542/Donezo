import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/breakpoints.dart';
import 'package:daily_tasks/core/widgets/feature_placeholder.dart';
import 'package:daily_tasks/features/statistics/model/stats_period_type.dart';
import 'package:daily_tasks/features/statistics/model/task_metric.dart';
import 'package:daily_tasks/features/statistics/states/statistics_state.dart';
import 'package:daily_tasks/features/statistics/widgets/daily_ranking_chart.dart';
import 'package:daily_tasks/features/statistics/widgets/day_ranking_section.dart';
import 'package:daily_tasks/features/statistics/widgets/in_progress_note.dart';
import 'package:daily_tasks/features/statistics/widgets/period_productivity_chart.dart';
import 'package:daily_tasks/features/statistics/widgets/period_selector.dart';
import 'package:daily_tasks/features/statistics/widgets/summary_grid.dart';
import 'package:daily_tasks/features/statistics/widgets/task_frequency_chart.dart';
import 'package:daily_tasks/features/statistics/widgets/task_ranking_section.dart';

class StatisticsView extends StatelessWidget {
  const StatisticsView({
    super.key,
    required this.state,
    required this.onPeriodTypeChanged,
    required this.onPrevious,
    required this.onNext,
    required this.onCurrent,
    required this.onMetricChanged,
  });

  static const double _wideMaxWidth = 1200;

  final StatisticsReady state;
  final ValueChanged<StatsPeriodType> onPeriodTypeChanged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onCurrent;
  final ValueChanged<TaskMetric> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= Breakpoints.wide;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWide ? _wideMaxWidth : Breakpoints.contentMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PeriodSelector(
                      period: state.period,
                      canGoPrevious: state.canGoPrevious,
                      canGoNext: state.canGoNext,
                      isCurrent: state.isCurrentPeriod,
                      onTypeChanged: onPeriodTypeChanged,
                      onPrevious: onPrevious,
                      onNext: onNext,
                      onCurrent: onCurrent,
                    ),
                    const SizedBox(height: 16),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...previous, if (current != null) current],
                      ),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: KeyedSubtree(
                        key: ValueKey<String>(state.period.key),
                        child: _body(isWide),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _body(bool isWide) {
    final statistics = state.statistics;
    final note = statistics.inProgressDays > 0
        ? InProgressNote(count: statistics.inProgressDays)
        : null;

    if (!statistics.hasData) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (note != null) ...[note, const SizedBox(height: 16)],
          const SizedBox(
            height: 280,
            child: FeaturePlaceholder(
              icon: Icons.insights_outlined,
              title: 'No statistics yet',
              message:
                  'No finished days in this period yet. Finish a day to see '
                  'your statistics.',
            ),
          ),
        ],
      );
    }

    const gap = SizedBox(height: 16);
    final summary = StatsSummaryGrid(statistics: statistics);
    final productivity = PeriodProductivityChart(statistics: statistics);
    final dailyChart = DailyRankingChart(statistics: statistics);
    final dayRanking = DayRankingSection(statistics: statistics);
    final taskChart = TaskFrequencyChart(ranking: state.taskRanking);
    final taskSection = TaskRankingSection(
      ranking: state.taskRanking,
      onMetricChanged: onMetricChanged,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (note != null) ...[note, gap],
        summary,
        gap,
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [productivity, gap, dailyChart, dayRanking],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [taskChart, taskSection],
                ),
              ),
            ],
          )
        else ...[
          productivity,
          gap,
          dailyChart,
          gap,
          taskChart,
          dayRanking,
          taskSection,
        ],
      ],
    );
  }
}
