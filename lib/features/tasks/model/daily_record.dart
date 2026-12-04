import 'package:equatable/equatable.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';

class DailyRecord extends Equatable {
  const DailyRecord({
    required this.dateKey,
    required this.generatedAt,
    this.startedAt,
    this.finishedAt,
    this.removedTemplateIds = const [],
  });

  final String dateKey;
  final DateTime generatedAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final List<String> removedTemplateIds;

  DayStatus get status {
    if (finishedAt != null) return DayStatus.finished;
    if (startedAt != null) return DayStatus.active;
    return DayStatus.planning;
  }

  DailyRecord start(DateTime at) => _copy(startedAt: at);

  DailyRecord finish(DateTime at) => _copy(finishedAt: at);

  DailyRecord withRemovedTemplate(String templateId) {
    if (removedTemplateIds.contains(templateId)) return this;
    return _copy(removedTemplateIds: [...removedTemplateIds, templateId]);
  }

  DailyRecord _copy({
    DateTime? startedAt,
    DateTime? finishedAt,
    List<String>? removedTemplateIds,
  }) {
    return DailyRecord(
      dateKey: dateKey,
      generatedAt: generatedAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      removedTemplateIds: removedTemplateIds ?? this.removedTemplateIds,
    );
  }

  @override
  List<Object?> get props => [
        dateKey,
        generatedAt,
        startedAt,
        finishedAt,
        removedTemplateIds,
      ];
}
