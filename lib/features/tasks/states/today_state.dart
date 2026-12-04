import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';

sealed class TodayState extends Equatable {
  const TodayState();
}

final class TodayLoading extends TodayState {
  const TodayLoading();

  @override
  List<Object?> get props => const [];
}

final class TodayLoaded extends TodayState {
  const TodayLoaded({required this.plan, this.message});

  final DayPlan plan;
  final String? message;

  @override
  List<Object?> get props => [plan, message];
}

final class TodayFailure extends TodayState {
  const TodayFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
