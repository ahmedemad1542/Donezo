import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/widgets/app_card.dart';
import 'package:daily_tasks/features/calendar/model/day_timing.dart';
import 'package:daily_tasks/features/tasks/model/day_status.dart';

class UnfinishedNotice extends StatelessWidget {
  const UnfinishedNotice({
    super.key,
    required this.status,
    required this.timing,
  });

  final DayStatus status;
  final DayTiming timing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      color: colorScheme.tertiaryContainer,
      outlined: false,
      padding: EdgeInsets.all(AppSpacing.md.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: colorScheme.onTertiaryContainer,
            size: 20.s,
          ),
          SizedBox(width: AppSpacing.md.s),
          Expanded(
            child: Text(
              _message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onTertiaryContainer,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  String get _message {
    return switch ((status, timing)) {
      (DayStatus.active, DayTiming.past) =>
        'This day was started but never finished. The progress below is '
            'what was saved.',
      (DayStatus.active, _) => 'This day is still in progress.',
      (DayStatus.planning, DayTiming.past) =>
        'This plan was never started, so it was not saved as a finished day.',
      (DayStatus.planning, _) => 'This plan has not been started yet.',
      (DayStatus.finished, _) => '',
    };
  }
}
