import 'package:equatable/equatable.dart';
import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/tasks/model/recurrence_type.dart';

class RecurringTask extends Equatable {
  const RecurringTask({
    required this.id,
    required this.title,
    required this.recurrenceType,
    required this.startDate,
    required this.createdAt,
    this.notes = '',
    this.weekdays = const [],
    this.endDate,
    this.isActive = true,
  });

  final String id;
  final String title;
  final String notes;
  final RecurrenceType recurrenceType;
  final List<int> weekdays;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final DateTime createdAt;

  bool occursOn(DateTime date) {
    if (!isActive) return false;
    final day = DateKeys.dateOnly(date);
    if (day.isBefore(DateKeys.dateOnly(startDate))) return false;
    final end = endDate;
    if (end != null && day.isAfter(DateKeys.dateOnly(end))) return false;
    return switch (recurrenceType) {
      RecurrenceType.daily => true,
      RecurrenceType.weekly => weekdays.contains(day.weekday),
    };
  }

  RecurringTask copyWith({
    String? title,
    String? notes,
    RecurrenceType? recurrenceType,
    List<int>? weekdays,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    bool? isActive,
  }) {
    return RecurringTask(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      weekdays: weekdays ?? this.weekdays,
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        notes,
        recurrenceType,
        weekdays,
        startDate,
        endDate,
        isActive,
        createdAt,
      ];
}
