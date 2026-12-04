import 'package:go_router/go_router.dart';
import 'package:daily_tasks/core/router/app_routes.dart';
import 'package:daily_tasks/core/widgets/app_shell.dart';
import 'package:daily_tasks/features/calendar/screen/calendar_screen.dart';
import 'package:daily_tasks/features/settings/screen/settings_screen.dart';
import 'package:daily_tasks/features/statistics/screen/statistics_screen.dart';
import 'package:daily_tasks/features/tasks/screen/recurring_task_form_screen.dart';
import 'package:daily_tasks/features/tasks/screen/recurring_tasks_screen.dart';
import 'package:daily_tasks/features/tasks/screen/today_screen.dart';

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                builder: (context, state) => const CalendarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.recurring,
                builder: (context, state) => const RecurringTasksScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.statistics,
                builder: (context, state) => const StatisticsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.recurringNew,
        builder: (context, state) => const RecurringTaskFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.recurringEditPattern,
        builder: (context, state) =>
            RecurringTaskFormScreen(taskId: state.pathParameters['id']),
      ),
    ],
  );
}
