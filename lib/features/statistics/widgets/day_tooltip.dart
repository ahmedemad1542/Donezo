import 'package:daily_tasks/core/utils/date_keys.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/features/statistics/model/day_stat.dart';

String dayTooltip(String dateKey, DayStat? stat) {
  final label = DateLabels.longDate(DateKeys.toDate(dateKey));
  if (stat == null) return '$label\nNo finished day';
  return '$label\n${stat.completed} of ${stat.total} completed '
      '(${stat.percentage}%)';
}
