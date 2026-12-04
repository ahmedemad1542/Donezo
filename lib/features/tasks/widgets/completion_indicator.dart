import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';

class CompletionIndicator extends StatelessWidget {
  const CompletionIndicator({super.key, required this.isCompleted});

  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      width: 24.s,
      height: 24.s,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isCompleted ? AppColors.completed : Colors.transparent,
        border: Border.all(
          color: isCompleted ? AppColors.completed : colorScheme.outline,
          width: 2,
        ),
      ),
      child: AnimatedScale(
        scale: isCompleted ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: Icon(Icons.check, size: 16.s, color: Colors.white),
      ),
    );
  }
}
