import 'package:equatable/equatable.dart';

class TaskStat extends Equatable {
  const TaskStat({
    required this.templateId,
    required this.title,
    required this.scheduled,
    required this.completed,
  });

  final String templateId;
  final String title;
  final int scheduled;
  final int completed;

  int get missed => scheduled - completed;
  double get rate => scheduled == 0 ? 0 : completed / scheduled;
  int get percentage => (rate * 100).round();

  @override
  List<Object?> get props => [templateId, title, scheduled, completed];
}
