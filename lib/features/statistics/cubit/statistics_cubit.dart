import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/calendar/model/calendar_bounds.dart';
import 'package:daily_tasks/features/statistics/model/period_statistics.dart';
import 'package:daily_tasks/features/statistics/model/stats_period.dart';
import 'package:daily_tasks/features/statistics/model/stats_period_type.dart';
import 'package:daily_tasks/features/statistics/model/task_metric.dart';
import 'package:daily_tasks/features/statistics/model/task_ranking.dart';
import 'package:daily_tasks/features/statistics/repository/statistics_repository.dart';
import 'package:daily_tasks/features/statistics/states/statistics_state.dart';

class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit(this._repository, {String Function()? todayKey})
      : _todayKey = todayKey ?? DateKeys.today,
        super(const StatisticsLoading()) {
    _subscription = _repository.changes.listen((_) => _onChanged());
  }

  final StatisticsRepository _repository;
  final String Function() _todayKey;
  final Map<String, PeriodStatistics> _cache = {};
  late final StreamSubscription<void> _subscription;

  StatsPeriodType _type = StatsPeriodType.week;
  DateTime _anchor = DateKeys.dateOnly(DateTime.now());
  TaskMetric _metric = TaskMetric.completions;
  bool _started = false;
  bool _refreshing = false;
  bool _dirty = false;
  int _ticket = 0;
  int _generation = 0;

  StatsPeriod get _period => StatsPeriod.of(_type, _anchor);

  DateTime get _today => DateKeys.toDate(_todayKey());

  Future<void> load() {
    _started = true;
    _anchor = _today;
    return _publish();
  }

  Future<void> refresh() {
    if (!_started) return load();
    _invalidate();
    return _publish();
  }

  Future<void> setPeriodType(StatsPeriodType type) {
    if (type == _type) return Future.value();
    final current = _period;
    _anchor = current.contains(_today) ? _today : current.start;
    _type = type;
    return _publish();
  }

  Future<void> goToPrevious() {
    final current = _period;
    if (!current.start.isAfter(CalendarBounds.first)) return Future.value();
    _anchor = current.previous().start;
    return _publish();
  }

  Future<void> goToNext() {
    final next = _period.next();
    if (next.start.isAfter(_today)) return Future.value();
    _anchor = next.start;
    return _publish();
  }

  Future<void> goToCurrent() {
    _anchor = _today;
    return _publish();
  }

  Future<void> setTaskMetric(TaskMetric metric) {
    if (metric == _metric) return Future.value();
    _metric = metric;
    return _publish();
  }

  Future<void> _publish() async {
    final ticket = ++_ticket;
    try {
      final period = _period;
      final statistics = await _statistics(period);
      if (isClosed || ticket != _ticket) return;
      emit(
        StatisticsReady(
          period: period,
          statistics: statistics,
          taskRanking: TaskRanking.from(statistics.tasks, _metric),
          todayKey: _todayKey(),
        ),
      );
    } on Object {
      if (!isClosed && ticket == _ticket && state is! StatisticsReady) {
        emit(const StatisticsFailure('Could not load statistics.'));
      }
    }
  }

  Future<PeriodStatistics> _statistics(StatsPeriod period) async {
    final cached = _cache[period.key];
    if (cached != null) return cached;
    final generation = _generation;
    final loaded = await _repository.getPeriod(period);
    if (generation == _generation) _cache[period.key] = loaded;
    return loaded;
  }

  void _invalidate() {
    _generation++;
    _cache.clear();
  }

  Future<void> _onChanged() async {
    if (!_started) return;
    if (_refreshing) {
      _dirty = true;
      return;
    }
    _refreshing = true;
    try {
      do {
        _dirty = false;
        _invalidate();
        await _publish();
      } while (_dirty && !isClosed);
    } finally {
      _refreshing = false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
