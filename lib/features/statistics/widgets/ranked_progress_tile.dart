import 'package:flutter/material.dart';
import 'package:daily_tasks/core/theme/app_colors.dart';
import 'package:daily_tasks/core/widgets/animated_progress_bar.dart';
import 'package:daily_tasks/core/widgets/app_card.dart';

class RankedProgressTile extends StatelessWidget {
  const RankedProgressTile({
    super.key,
    required this.rank,
    required this.title,
    required this.subtitle,
    required this.value,
    this.highlighted = false,
  });

  final int rank;
  final String title;
  final String subtitle;
  final double value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: highlighted
                    ? AppColors.completed.withValues(alpha: 0.2)
                    : colorScheme.surfaceContainerHighest,
                child: Text('$rank', style: textTheme.labelMedium),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyLarge,
                    ),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (highlighted)
                const Icon(Icons.star, color: AppColors.partial, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedProgressBar(value: value),
        ],
      ),
    );
  }
}
