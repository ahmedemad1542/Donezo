import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';

class DailyTaskGenerator {
  const DailyTaskGenerator();

  static int nextSortOrder(List<DailyTask> tasks) {
    return tasks.fold<int>(
          -1,
          (highest, task) => task.sortOrder > highest ? task.sortOrder : highest,
        ) +
        1;
  }

  List<DailyTask> generate({
    required List<RecurringTask> templates,
    required String dateKey,
    required List<DailyTask> existingTasks,
    required DateTime now,
    Set<String> excludedTemplateIds = const {},
  }) {
    final date = DateKeys.toDate(dateKey);
    final existingIds = {for (final task in existingTasks) task.id};
    var sortOrder = nextSortOrder(existingTasks);
    final generated = <DailyTask>[];

    for (final template in templates) {
      if (!template.occursOn(date)) continue;
      if (excludedTemplateIds.contains(template.id)) continue;
      if (existingIds.contains(DailyTask.idFor(template.id, dateKey))) continue;
      generated.add(
        DailyTask.fromTemplate(
          template,
          dateKey: dateKey,
          sortOrder: sortOrder++,
          createdAt: now,
        ),
      );
    }
    return generated;
  }
}
