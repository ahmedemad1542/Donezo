import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/router/app_routes.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/widgets/confirm_dialog.dart';
import 'package:daily_tasks/core/widgets/content_width.dart';
import 'package:daily_tasks/core/widgets/error_retry_view.dart';
import 'package:daily_tasks/core/widgets/feature_placeholder.dart';
import 'package:daily_tasks/core/widgets/loading_view.dart';
import 'package:daily_tasks/core/widgets/section_header.dart';
import 'package:daily_tasks/features/tasks/cubit/recurring_tasks_cubit.dart';
import 'package:daily_tasks/features/tasks/model/recurring_task.dart';
import 'package:daily_tasks/features/tasks/states/recurring_tasks_state.dart';
import 'package:daily_tasks/features/tasks/widgets/recurring_task_tile.dart';

class RecurringTasksScreen extends StatelessWidget {
  const RecurringTasksScreen({super.key});

  Future<void> _delete(BuildContext context, RecurringTask task) async {
    final cubit = context.read<RecurringTasksCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete "${task.title}"?',
      message:
          'It will no longer appear in new days. Days that already include '
          'it keep their tasks.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) await cubit.delete(task.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recurring tasks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.recurringNew),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: BlocConsumer<RecurringTasksCubit, RecurringTasksState>(
        listenWhen: (previous, current) =>
            current is RecurringTasksLoaded &&
            current.message != null &&
            (previous is! RecurringTasksLoaded ||
                previous.message != current.message),
        listener: (context, state) {
          if (state is RecurringTasksLoaded && state.message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message!)));
          }
        },
        buildWhen: (previous, current) =>
            previous is! RecurringTasksLoaded ||
            current is! RecurringTasksLoaded ||
            previous.tasks != current.tasks,
        builder: (context, state) {
          return switch (state) {
            RecurringTasksLoading() => const LoadingView(),
            RecurringTasksFailure(:final message) => ErrorRetryView(
                message: message,
                onRetry: context.read<RecurringTasksCubit>().load,
              ),
            RecurringTasksLoaded(:final tasks) when tasks.isEmpty =>
              FeaturePlaceholder(
                icon: Icons.repeat,
                title: 'No recurring tasks yet',
                message:
                    'Add a task that repeats and it will join your plan '
                    'automatically.',
                actionLabel: 'Add recurring task',
                onAction: () => context.push(AppRoutes.recurringNew),
              ),
            final RecurringTasksLoaded loaded => _buildList(context, loaded),
          };
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, RecurringTasksLoaded state) {
    final cubit = context.read<RecurringTasksCubit>();
    final sections = [
      ('Active', state.activeTasks),
      ('Inactive', state.inactiveTasks),
    ];

    return ContentWidth(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg.s,
          0,
          AppSpacing.lg.s,
          96.s,
        ),
        children: [
          for (final (title, tasks) in sections)
            if (tasks.isNotEmpty) ...[
              SectionHeader(title: '$title (${tasks.length})'),
              for (final task in tasks)
                RecurringTaskTile(
                  key: ValueKey(task.id),
                  task: task,
                  onToggleActive: (active) =>
                      cubit.setActive(task.id, active: active),
                  onEdit: () => context.push(AppRoutes.recurringEdit(task.id)),
                  onDelete: () => _delete(context, task),
                ),
            ],
        ],
      ),
    );
  }
}
