import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_tasks/core/responsive/scaled_size.dart';
import 'package:daily_tasks/core/theme/app_spacing.dart';
import 'package:daily_tasks/core/widgets/app_card.dart';
import 'package:daily_tasks/core/widgets/app_logo.dart';
import 'package:daily_tasks/core/widgets/content_width.dart';
import 'package:daily_tasks/features/settings/cubit/theme_cubit.dart';
import 'package:daily_tasks/features/settings/states/theme_state.dart';
import 'package:daily_tasks/features/settings/widgets/theme_mode_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ContentWidth(
        child: ListView(
          padding: EdgeInsets.all(AppSpacing.lg.s),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Appearance', style: textTheme.titleMedium),
                  SizedBox(height: AppSpacing.xs.s),
                  Text(
                    'Choose how the app looks. System follows your device.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg.s),
                  BlocBuilder<ThemeCubit, ThemeState>(
                    builder: (context, state) {
                      return ThemeModeSelector(
                        selected: state.themeMode,
                        onChanged: context.read<ThemeCubit>().setThemeMode,
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.lg.s),
            AppCard(
              child: Row(
                children: [
                  AppLogo(size: 56.s),
                  SizedBox(width: AppSpacing.lg.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily Tasks', style: textTheme.titleMedium),
                        Text(
                          'Your tasks and history are stored on this device.',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
