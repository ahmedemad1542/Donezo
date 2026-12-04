import 'package:daily_tasks/features/tasks/model/recurrence_type.dart';

class RecurringTaskInput {
  const RecurringTaskInput({
    required this.title,
    required this.recurrenceType,
    required this.startDate,
    this.notes = '',
    this.weekdays = const {},
    this.endDate,
  });

  final String title;
  final String notes;
  final RecurrenceType recurrenceType;
  final Set<int> weekdays;
  final DateTime startDate;
  final DateTime? endDate;
}
