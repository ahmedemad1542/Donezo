import 'package:flutter/material.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';
import 'package:daily_tasks/features/calendar/model/day_indicator.dart';

class DayMarker extends StatelessWidget {
  const DayMarker({
    super.key,
    required this.indicator,
    this.isFinished = true,
    this.size = 8,
  });

  final DayIndicator indicator;
  final bool isFinished;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = switch (indicator) {
      DayIndicator.completed => AppColors.completed,
      DayIndicator.partial => AppColors.partial,
      DayIndicator.none => colorScheme.error,
      DayIndicator.noPlan => colorScheme.outlineVariant,
    };
    final filled = isFinished && indicator != DayIndicator.noPlan;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color : null,
        border: filled
            ? null
            : Border.all(
                color: color,
                width: indicator == DayIndicator.noPlan ? 1 : 1.5,
              ),
      ),
    );
  }
}
