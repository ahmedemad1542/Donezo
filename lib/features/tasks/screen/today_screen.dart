import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tasks/core/widgets/confirm_dialog.dart';
import 'package:daily_tasks/core/widgets/error_retry_view.dart';
import 'package:daily_tasks/core/widgets/loading_view.dart';
import 'package:daily_tasks/features/tasks/cubit/today_cubit.dart';
import 'package:daily_tasks/features/tasks/model/daily_task.dart';
import 'package:daily_tasks/features/tasks/model/day_plan.dart';
import 'package:daily_tasks/features/tasks/states/today_state.dart';
import 'package:daily_tasks/features/tasks/widgets/task_editor_sheet.dart';
import 'package:daily_tasks/features/tasks/widgets/today_view.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  Future<void> _addTask(BuildContext context) async {
    final cubit = context.read<TodayCubit>();
    final draft = await showTaskEditorSheet(context);
    if (draft != null) {
      await cubit.addTask(title: draft.title, notes: draft.notes);
    }
  }

  Future<void> _editTask(BuildContext context, DailyTask task) async {
    final cubit = context.read<TodayCubit>();
    final draft = await showTaskEditorSheet(context, task: task);
    if (draft != null) {
      await cubit.updateTask(task.id, title: draft.title, notes: draft.notes);
    }
  }

  Future<void> _start(BuildContext context) async {
    final cubit = context.read<TodayCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Save and start the day?',
      message:
          'Tasks cannot be added, edited or removed after the day starts. '
          'You can still mark them complete.',
      confirmLabel: 'Start day',
    );
    if (confirmed) await cubit.startDay();
  }

  Future<void> _finish(BuildContext context, DayPlan plan) async {
    final cubit = context.read<TodayCubit>();
    final remaining = plan.remainingCount;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Finish the day?',
      message: remaining == 0
          ? 'All tasks are complete. The day will be saved and locked.'
          : '$remaining unfinished ${remaining == 1 ? 'task' : 'tasks'} '
              'will be saved as they are. The day cannot be changed '
              'afterwards.',
      confirmLabel: 'Finish day',
    );
    if (confirmed) await cubit.finishDay();
  }

  void _toggle(BuildContext context, DailyTask task, bool completed) {
    HapticFeedback.selectionClick();
    context.read<TodayCubit>().setTaskCompleted(task.id, completed: completed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: BlocConsumer<TodayCubit, TodayState>(
        listenWhen: (previous, current) =>
            current is TodayLoaded &&
            current.message != null &&
            (previous is! TodayLoaded || previous.message != current.message),
        listener: (context, state) {
          if (state is TodayLoaded && state.message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message!)));
          }
        },
        buildWhen: (previous, current) =>
            previous is! TodayLoaded ||
            current is! TodayLoaded ||
            previous.plan != current.plan,
        builder: (context, state) {
          return switch (state) {
            TodayLoading() => const LoadingView(),
            TodayFailure(:final message) => ErrorRetryView(
                message: message,
                onRetry: context.read<TodayCubit>().load,
              ),
            TodayLoaded(:final plan) => TodayView(
                plan: plan,
                onAddTask: () => _addTask(context),
                onEditTask: (task) => _editTask(context, task),
                onDeleteTask: (task) =>
                    context.read<TodayCubit>().deleteTask(task.id),
                onToggleTask: (task, completed) =>
                    _toggle(context, task, completed),
                onStart: () => _start(context),
                onFinish: () => _finish(context, plan),
              ),
          };
        },
      ),
    );
  }
}
