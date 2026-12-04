import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:daily_tasks/core/constants/hive_boxes.dart';
import 'package:daily_tasks/core/storage/hive_initializer.dart';
import 'package:daily_tasks/features/calendar/cubit/calendar_cubit.dart';
import 'package:daily_tasks/features/calendar/repository/history_repository.dart';
import 'package:daily_tasks/features/calendar/repository/history_repository_impl.dart';
import 'package:daily_tasks/features/settings/cubit/theme_cubit.dart';
import 'package:daily_tasks/features/settings/repository/settings_repository.dart';
import 'package:daily_tasks/features/statistics/cubit/statistics_cubit.dart';
import 'package:daily_tasks/features/statistics/repository/statistics_repository.dart';
import 'package:daily_tasks/features/statistics/repository/statistics_repository_impl.dart';
import 'package:daily_tasks/features/tasks/cubit/recurring_tasks_cubit.dart';
import 'package:daily_tasks/features/tasks/cubit/today_cubit.dart';
import 'package:daily_tasks/features/tasks/model/daily_record.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';
import 'package:daily_tasks/features/tasks/repository/daily_record_repository.dart';
import 'package:daily_tasks/features/tasks/repository/daily_task_repository.dart';
import 'package:daily_tasks/features/tasks/repository/day_repository.dart';
import 'package:daily_tasks/features/tasks/repository/day_repository_impl.dart';
import 'package:daily_tasks/features/tasks/repository/hive_daily_record_repository.dart';
import 'package:daily_tasks/features/tasks/repository/hive_daily_task_repository.dart';
import 'package:daily_tasks/features/tasks/repository/hive_recurring_task_repository.dart';
import 'package:daily_tasks/features/tasks/repository/recurring_task_repository.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  await getIt.reset();
  await HiveInitializer.init();
  final preferences = await SharedPreferences.getInstance();

  getIt
    ..registerSingleton<SharedPreferences>(preferences)
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepository(getIt<SharedPreferences>()),
    )
    ..registerLazySingleton<RecurringTaskRepository>(
      () => HiveRecurringTaskRepository(
        Hive.box<RecurringTask>(HiveBoxes.recurringTasks),
      ),
    )
    ..registerLazySingleton<DailyTaskRepository>(
      () => HiveDailyTaskRepository(Hive.box<DailyTask>(HiveBoxes.dailyTasks)),
    )
    ..registerLazySingleton<DailyRecordRepository>(
      () => HiveDailyRecordRepository(
        Hive.box<DailyRecord>(HiveBoxes.dailyRecords),
      ),
    )
    ..registerLazySingleton<DayRepository>(
      () => DayRepositoryImpl(
        recurringTasks: getIt<RecurringTaskRepository>(),
        dailyTasks: getIt<DailyTaskRepository>(),
        records: getIt<DailyRecordRepository>(),
      ),
    )
    ..registerLazySingleton<HistoryRepository>(
      () => HistoryRepositoryImpl(
        records: getIt<DailyRecordRepository>(),
        dailyTasks: getIt<DailyTaskRepository>(),
      ),
    )
    ..registerLazySingleton<StatisticsRepository>(
      () => StatisticsRepositoryImpl(
        records: getIt<DailyRecordRepository>(),
        dailyTasks: getIt<DailyTaskRepository>(),
      ),
    )
    ..registerFactory<ThemeCubit>(
      () => ThemeCubit(getIt<SettingsRepository>()),
    )
    ..registerFactory<RecurringTasksCubit>(
      () => RecurringTasksCubit(getIt<RecurringTaskRepository>()),
    )
    ..registerFactory<CalendarCubit>(
      () => CalendarCubit(getIt<HistoryRepository>()),
    )
    ..registerFactory<StatisticsCubit>(
      () => StatisticsCubit(getIt<StatisticsRepository>()),
    )
    ..registerFactory<TodayCubit>(() => TodayCubit(getIt<DayRepository>()));
}
