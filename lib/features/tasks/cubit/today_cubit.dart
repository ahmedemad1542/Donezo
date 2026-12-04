import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';
import 'package:daily_tasks/features/tasks/model/day_workflow_exception.dart';
import 'package:daily_tasks/features/tasks/repository/day_repository.dart';
import 'package:daily_tasks/features/tasks/states/today_state.dart';

class TodayCubit extends Cubit<TodayState> {
  TodayCubit(this._repository, {String Function()? todayKey})
      : _todayKey = todayKey ?? DateKeys.today,
        super(const TodayLoading()) {
    _subscription = _repository.templatesChanged.listen((_) {
      final current = state;
      if (current is TodayLoaded &&
          current.plan.status == DayStatus.planning) {
        refresh();
      }
    });
  }

  static const String _genericError = 'Something went wrong. Please try again.';

  final DayRepository _repository;
  final String Function() _todayKey;
  late final StreamSubscription<void> _subscription;

  Future<void> load() async {
    if (state is! TodayLoaded) emit(const TodayLoading());
    await refresh();
  }

  Future<void> refresh() async {
    try {
      final plan = await _repository.loadDay(_todayKey());
      if (!isClosed) emit(TodayLoaded(plan: plan));
    } on Object {
      if (!isClosed && state is! TodayLoaded) {
        emit(const TodayFailure(_genericError));
      }
    }
  }

  Future<void> addTask({required String title, String notes = ''}) {
    return _run(
      (plan) => _repository.addTask(plan.dateKey, title: title, notes: notes),
    );
  }

  Future<void> updateTask(
    String taskId, {
    required String title,
    String notes = '',
  }) {
    return _run(
      (_) => _repository.updateTask(taskId, title: title, notes: notes),
    );
  }

  Future<void> deleteTask(String taskId) {
    return _run((_) => _repository.deleteTask(taskId));
  }

  Future<void> startDay() {
    return _run((plan) => _repository.startDay(plan.dateKey));
  }

  Future<void> setTaskCompleted(String taskId, {required bool completed}) {
    return _run(
      (_) => _repository.setTaskCompleted(taskId, completed: completed),
    );
  }

  Future<void> finishDay() {
    return _run((plan) => _repository.finishDay(plan.dateKey));
  }

  Future<void> _run(Future<DayPlan> Function(DayPlan plan) action) async {
    final current = state;
    if (current is! TodayLoaded) return;
    try {
      final plan = await action(current.plan);
      if (!isClosed) emit(TodayLoaded(plan: plan));
    } on DayWorkflowException catch (error) {
      if (!isClosed) {
        emit(TodayLoaded(plan: current.plan, message: error.message));
      }
    } on Object {
      if (!isClosed) {
        emit(TodayLoaded(plan: current.plan, message: _genericError));
      }
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
