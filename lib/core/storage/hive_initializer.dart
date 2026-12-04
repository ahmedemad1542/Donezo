import 'package:hive_flutter/hive_flutter.dart';
import 'package:daily_tasks/core/constants/hive_boxes.dart';
import 'package:daily_tasks/features/tasks/model/daily_record.dart';
import 'package:daily_tasks/features/tasks/model/daily_record_adapter.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/daily_task_adapter.dart';
import 'package:daily_tasks/features/tasks/model/recurrence_type_adapter.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task_adapter.dart';

abstract final class HiveInitializer {
  static Future<void> init() async {
    await Hive.initFlutter();
    await openBoxes();
  }

  static Future<void> openBoxes() async {
    registerAdapters();
    await Hive.openBox<RecurringTask>(HiveBoxes.recurringTasks);
    await Hive.openBox<DailyTask>(HiveBoxes.dailyTasks);
    await Hive.openBox<DailyRecord>(HiveBoxes.dailyRecords);
  }

  static void registerAdapters() {
    _register(RecurrenceTypeAdapter());
    _register(RecurringTaskAdapter());
    _register(DailyTaskAdapter());
    _register(DailyRecordAdapter());
  }

  static void _register<T>(TypeAdapter<T> adapter) {
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter(adapter);
    }
  }
}
