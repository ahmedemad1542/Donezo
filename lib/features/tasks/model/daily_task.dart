import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';

class DailyTask extends Equatable {
  const DailyTask({
    required this.id,
    required this.dateKey,
    required this.title,
    required this.createdAt,
    this.templateId,
    this.notes = '',
    this.isCompleted = false,
    this.completedAt,
    this.sortOrder = 0,
  });

  factory DailyTask.fromTemplate(
    RecurringTask template, {
    required String dateKey,
    required int sortOrder,
    required DateTime createdAt,
  }) {
    return DailyTask(
      id: idFor(template.id, dateKey),
      templateId: template.id,
      dateKey: dateKey,
      title: template.title,
      notes: template.notes,
      sortOrder: sortOrder,
      createdAt: createdAt,
    );
  }

  static String idFor(String templateId, String dateKey) =>
      '${dateKey}_$templateId';

  final String id;
  final String? templateId;
  final String dateKey;
  final String title;
  final String notes;
  final bool isCompleted;
  final DateTime? completedAt;
  final int sortOrder;
  final DateTime createdAt;

  bool get isFromTemplate => templateId != null;

  DailyTask markCompleted(DateTime at) => _copy(isCompleted: true, at: at);

  DailyTask markPending() => _copy(isCompleted: false, at: null);

  DailyTask copyWith({String? title, String? notes, int? sortOrder}) {
    return DailyTask(
      id: id,
      templateId: templateId,
      dateKey: dateKey,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      isCompleted: isCompleted,
      completedAt: completedAt,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
    );
  }

  DailyTask _copy({required bool isCompleted, required DateTime? at}) {
    return DailyTask(
      id: id,
      templateId: templateId,
      dateKey: dateKey,
      title: title,
      notes: notes,
      isCompleted: isCompleted,
      completedAt: at,
      sortOrder: sortOrder,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        templateId,
        dateKey,
        title,
        notes,
        isCompleted,
        completedAt,
        sortOrder,
        createdAt,
      ];
}
