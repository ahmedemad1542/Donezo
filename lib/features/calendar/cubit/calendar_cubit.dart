import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/calendar/model/calendar_bounds.dart';
import 'package:daily_tasks/features/calendar/model/month_summary.dart';
import 'package:daily_tasks/features/calendar/repository/history_repository.dart';
import 'package:daily_tasks/features/calendar/states/calendar_state.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit(this._repository, {String Function()? todayKey})
      : _todayKey = todayKey ?? DateKeys.today,
        super(const CalendarLoading()) {
    _subscription = _repository.changes.listen((_) => _onChanged());
  }

  final HistoryRepository _repository;
  final String Function() _todayKey;
  final Map<String, MonthSummary> _monthCache = {};
  final Map<String, DayPlan?> _dayCache = {};
  late final StreamSubscription<void> _subscription;

  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String _selectedKey = DateKeys.today();
  bool _isForward = true;
  bool _started = false;
  bool _refreshing = false;
  bool _dirty = false;
  int _ticket = 0;
  int _generation = 0;

  Future<void> load() {
    final today = DateKeys.toDate(_todayKey());
    _started = true;
    _selectedKey = DateKeys.fromDate(today);
    _focusedMonth = DateTime(today.year, today.month);
    _isForward = true;
    return _publish();
  }

  Future<void> refresh() {
    if (!_started) return load();
    _invalidate();
    return _publish();
  }

  Future<void> goToToday() => selectDate(DateKeys.toDate(_todayKey()));

  Future<void> selectDate(DateTime date) {
    if (!CalendarBounds.contains(date)) return Future.value();
    _selectedKey = DateKeys.fromDate(date);
    _moveFocusTo(DateTime(date.year, date.month));
    return _publish();
  }

  Future<void> goToMonth(DateTime month) {
    _moveFocusTo(CalendarBounds.clampMonth(month));
    return _publish();
  }

  Future<void> goToPreviousMonth() => goToMonth(
        DateTime(_focusedMonth.year, _focusedMonth.month - 1),
      );

  Future<void> goToNextMonth() => goToMonth(
        DateTime(_focusedMonth.year, _focusedMonth.month + 1),
      );

  void _moveFocusTo(DateTime month) {
    if (month == _focusedMonth) return;
    _isForward = month.isAfter(_focusedMonth);
    _focusedMonth = month;
  }

  Future<void> _publish() async {
    final ticket = ++_ticket;
    try {
      final month = await _month(_focusedMonth);
      final detail = await _day(_selectedKey);
      if (isClosed || ticket != _ticket) return;
      emit(
        CalendarReady(
          focusedMonth: _focusedMonth,
          selectedDateKey: _selectedKey,
          todayKey: _todayKey(),
          month: month,
          detail: detail,
          isForward: _isForward,
        ),
      );
    } on Object {
      if (!isClosed && ticket == _ticket && state is! CalendarReady) {
        emit(const CalendarFailure('Could not load the calendar.'));
      }
    }
  }

  Future<MonthSummary> _month(DateTime month) async {
    final key = MonthSummary.keyFor(month.year, month.month);
    final cached = _monthCache[key];
    if (cached != null) return cached;
    final generation = _generation;
    final loaded = await _repository.getMonth(month.year, month.month);
    if (generation == _generation) _monthCache[key] = loaded;
    return loaded;
  }

  Future<DayPlan?> _day(String dateKey) async {
    if (_dayCache.containsKey(dateKey)) return _dayCache[dateKey];
    final generation = _generation;
    final loaded = await _repository.getDay(dateKey);
    if (generation == _generation) _dayCache[dateKey] = loaded;
    return loaded;
  }

  void _invalidate() {
    _generation++;
    _monthCache.clear();
    _dayCache.clear();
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
