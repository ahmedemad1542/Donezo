import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:daily_tasks/core/di/injection.dart';
import 'package:daily_tasks/core/router/app_router.dart';
import 'package:daily_tasks/core/theme/app_theme.dart';
import 'package:daily_tasks/core/widgets/refresh_trigger.dart';
import 'package:daily_tasks/features/calendar/cubit/calendar_cubit.dart';
import 'package:daily_tasks/features/settings/cubit/theme_cubit.dart';
import 'package:daily_tasks/features/settings/states/theme_state.dart';
import 'package:daily_tasks/features/statistics/cubit/statistics_cubit.dart';
import 'package:daily_tasks/features/tasks/cubit/recurring_tasks_cubit.dart';
import 'package:daily_tasks/features/tasks/cubit/today_cubit.dart';

class App extends StatelessWidget {
  const App({super.key});

  static void _refreshAll(BuildContext context) {
    context.read<TodayCubit>().refresh();
    context.read<CalendarCubit>().refresh();
    context.read<StatisticsCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => getIt<ThemeCubit>()),
        BlocProvider<RecurringTasksCubit>(
          create: (_) => getIt<RecurringTasksCubit>()..load(),
        ),
        BlocProvider<TodayCubit>(create: (_) => getIt<TodayCubit>()..load()),
        BlocProvider<CalendarCubit>(
          create: (_) => getIt<CalendarCubit>()..load(),
        ),
        BlocProvider<StatisticsCubit>(
          create: (_) => getIt<StatisticsCubit>()..load(),
        ),
      ],
      child: Builder(
        builder: (context) => RefreshTrigger(
          onRefresh: () => _refreshAll(context),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            splitScreenMode: true,
            builder: (context, _) {
              return BlocBuilder<ThemeCubit, ThemeState>(
                buildWhen: (previous, current) =>
                    previous.themeMode != current.themeMode,
                builder: (context, state) {
                  return MaterialApp.router(
                    title: 'Daily Tasks',
                    debugShowCheckedModeBanner: false,
                    theme: AppTheme.light,
                    darkTheme: AppTheme.dark,
                    themeMode: state.themeMode,
                    routerConfig: AppRouter.router,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
