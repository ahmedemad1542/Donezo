import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/widgets/feature_placeholder.dart';
import 'package:daily_tasks/features/calendar/model/day_timing.dart';

class DayEmptyState extends StatelessWidget {
  const DayEmptyState({
    super.key,
    required this.timing,
    this.hadEmptyRecord = false,
  });

  final DayTiming timing;
  final bool hadEmptyRecord;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220.s,
      child: FeaturePlaceholder(icon: _icon, message: _message),
    );
  }

  IconData get _icon {
    return timing == DayTiming.past
        ? Icons.event_busy_outlined
        : Icons.event_available_outlined;
  }

  String get _message {
    if (hadEmptyRecord) return 'No tasks were planned for this day.';
    return switch (timing) {
      DayTiming.past =>
        'No record for this day. Days that were never planned are not saved.',
      DayTiming.today =>
        'Nothing is planned for today yet. Open the Today tab to plan it.',
      DayTiming.future =>
        'Nothing here yet. Tasks for a day are created when the day arrives.',
    };
  }
}
