import 'package:flutter/material.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';

class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = value >= 1 ? AppColors.completed : colorScheme.primary;

    return Semantics(
      value: '${(value * 100).round()} percent',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (context, animated, _) {
          return Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: color),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, animatedColor, _) =>
                        LinearProgressIndicator(
                      value: animated,
                      minHeight: 10.s,
                      color: animatedColor,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.md.s),
              SizedBox(
                width: 48.s,
                child: Text(
                  '${(animated * 100).round()}%',
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
