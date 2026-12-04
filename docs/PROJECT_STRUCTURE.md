# Project structure

```
daily_tasks
|-- assets
|   `-- icon
|       |-- app_icon.png
|       `-- app_icon_foreground.png
|-- docs
|   `-- ARCHITECTURE.md
|-- lib
|   |-- core
|   |   |-- bootstrap
|   |   |   |-- app_bootstrap.dart
|   |   |   |-- splash_view.dart
|   |   |   `-- startup_error_view.dart
|   |   |-- constants
|   |   |   |-- hive_boxes.dart
|   |   |   |-- hive_type_ids.dart
|   |   |   `-- storage_keys.dart
|   |   |-- di
|   |   |   `-- injection.dart
|   |   |-- error
|   |   |   `-- friendly_error_widget.dart
|   |   |-- responsive
|   |   |   |-- breakpoints.dart
|   |   |   `-- scaled_size.dart
|   |   |-- router
|   |   |   |-- app_router.dart
|   |   |   `-- app_routes.dart
|   |   |-- storage
|   |   |   `-- hive_initializer.dart
|   |   |-- theme
|   |   |   |-- app_colors.dart
|   |   |   |-- app_inputs.dart
|   |   |   |-- app_spacing.dart
|   |   |   `-- app_theme.dart
|   |   |-- utils
|   |   |   |-- date_keys.dart
|   |   |   |-- date_labels.dart
|   |   |   |-- id_generator.dart
|   |   |   `-- stream_merge.dart
|   |   `-- widgets
|   |       |-- animated_progress_bar.dart
|   |       |-- app_card.dart
|   |       |-- app_logo.dart
|   |       |-- app_shell.dart
|   |       |-- confirm_dialog.dart
|   |       |-- content_width.dart
|   |       |-- edit_delete_menu.dart
|   |       |-- error_retry_view.dart
|   |       |-- feature_placeholder.dart
|   |       |-- loading_view.dart
|   |       |-- refresh_trigger.dart
|   |       `-- section_header.dart
|   |-- features
|   |   |-- calendar
|   |   |   |-- cubit
|   |   |   |   `-- calendar_cubit.dart
|   |   |   |-- model
|   |   |   |   |-- calendar_bounds.dart
|   |   |   |   |-- day_indicator.dart
|   |   |   |   |-- day_summary.dart
|   |   |   |   |-- day_timing.dart
|   |   |   |   `-- month_summary.dart
|   |   |   |-- repository
|   |   |   |   |-- history_repository.dart
|   |   |   |   `-- history_repository_impl.dart
|   |   |   |-- screen
|   |   |   |   `-- calendar_screen.dart
|   |   |   |-- states
|   |   |   |   `-- calendar_state.dart
|   |   |   `-- widgets
|   |   |       |-- calendar_day_cell.dart
|   |   |       |-- calendar_legend.dart
|   |   |       |-- calendar_month_header.dart
|   |   |       |-- calendar_panel.dart
|   |   |       |-- calendar_view.dart
|   |   |       |-- day_empty_state.dart
|   |   |       |-- day_history_content.dart
|   |   |       |-- day_history_panel.dart
|   |   |       |-- day_marker.dart
|   |   |       |-- month_grid.dart
|   |   |       |-- month_year_picker.dart
|   |   |       |-- unfinished_notice.dart
|   |   |       `-- weekday_header_row.dart
|   |   |-- settings
|   |   |   |-- cubit
|   |   |   |   `-- theme_cubit.dart
|   |   |   |-- repository
|   |   |   |   `-- settings_repository.dart
|   |   |   |-- screen
|   |   |   |   `-- settings_screen.dart
|   |   |   |-- states
|   |   |   |   `-- theme_state.dart
|   |   |   `-- widgets
|   |   |       `-- theme_mode_selector.dart
|   |   |-- statistics
|   |   |   |-- cubit
|   |   |   |   `-- statistics_cubit.dart
|   |   |   |-- model
|   |   |   |   |-- chart_axis.dart
|   |   |   |   |-- day_slot.dart
|   |   |   |   |-- day_stat.dart
|   |   |   |   |-- period_statistics.dart
|   |   |   |   |-- stats_period.dart
|   |   |   |   |-- stats_period_type.dart
|   |   |   |   |-- task_metric.dart
|   |   |   |   |-- task_ranking.dart
|   |   |   |   `-- task_stat.dart
|   |   |   |-- repository
|   |   |   |   |-- statistics_calculator.dart
|   |   |   |   |-- statistics_repository.dart
|   |   |   |   `-- statistics_repository_impl.dart
|   |   |   |-- screen
|   |   |   |   `-- statistics_screen.dart
|   |   |   |-- states
|   |   |   |   `-- statistics_state.dart
|   |   |   `-- widgets
|   |   |       |-- chart_card.dart
|   |   |       |-- daily_ranking_chart.dart
|   |   |       |-- day_ranking_section.dart
|   |   |       |-- day_tooltip.dart
|   |   |       |-- in_progress_note.dart
|   |   |       |-- period_productivity_chart.dart
|   |   |       |-- period_selector.dart
|   |   |       |-- ranked_progress_tile.dart
|   |   |       |-- stat_tile.dart
|   |   |       |-- statistics_view.dart
|   |   |       |-- stats_bar_chart.dart
|   |   |       |-- stats_line_chart.dart
|   |   |       |-- summary_grid.dart
|   |   |       |-- task_frequency_chart.dart
|   |   |       `-- task_ranking_section.dart
|   |   `-- tasks
|   |       |-- cubit
|   |       |   |-- recurring_tasks_cubit.dart
|   |       |   `-- today_cubit.dart
|   |       |-- model
|   |       |   |-- daily_record.dart
|   |       |   |-- daily_record_adapter.dart
|   |       |   |-- daily_task.dart
|   |       |   |-- daily_task_adapter.dart
|   |       |   |-- day_plan.dart
|   |       |   |-- day_status.dart
|   |       |   |-- day_workflow_exception.dart
|   |       |   |-- recurrence_type.dart
|   |       |   |-- recurrence_type_adapter.dart
|   |       |   |-- recurring_task.dart
|   |       |   |-- recurring_task_adapter.dart
|   |       |   |-- recurring_task_input.dart
|   |       |   `-- task_limits.dart
|   |       |-- repository
|   |       |   |-- daily_record_repository.dart
|   |       |   |-- daily_task_generator.dart
|   |       |   |-- daily_task_repository.dart
|   |       |   |-- day_repository.dart
|   |       |   |-- day_repository_impl.dart
|   |       |   |-- hive_daily_record_repository.dart
|   |       |   |-- hive_daily_task_repository.dart
|   |       |   |-- hive_recurring_task_repository.dart
|   |       |   `-- recurring_task_repository.dart
|   |       |-- screen
|   |       |   |-- recurring_task_form_screen.dart
|   |       |   |-- recurring_tasks_screen.dart
|   |       |   `-- today_screen.dart
|   |       |-- states
|   |       |   |-- recurring_tasks_state.dart
|   |       |   `-- today_state.dart
|   |       `-- widgets
|   |           |-- completion_indicator.dart
|   |           |-- date_field.dart
|   |           |-- day_action_bar.dart
|   |           |-- day_header.dart
|   |           |-- day_progress_card.dart
|   |           |-- day_status_chip.dart
|   |           |-- recurring_task_tile.dart
|   |           |-- task_counts_row.dart
|   |           |-- task_editor_sheet.dart
|   |           |-- task_section.dart
|   |           |-- task_tile.dart
|   |           |-- today_view.dart
|   |           `-- weekday_selector.dart
|   |-- app.dart
|   `-- main.dart
|-- test
|   |-- core
|   |   |-- widgets
|   |   |   `-- core_widgets_test.dart
|   |   |-- app_bootstrap_test.dart
|   |   |-- app_shell_test.dart
|   |   |-- app_theme_test.dart
|   |   |-- date_keys_test.dart
|   |   |-- date_labels_test.dart
|   |   |-- id_generator_test.dart
|   |   |-- refresh_trigger_test.dart
|   |   `-- scaled_size_test.dart
|   |-- features
|   |   |-- calendar
|   |   |   |-- calendar_cubit_test.dart
|   |   |   |-- calendar_models_test.dart
|   |   |   |-- calendar_navigation_widgets_test.dart
|   |   |   |-- calendar_view_test.dart
|   |   |   |-- day_history_panel_test.dart
|   |   |   |-- history_repository_test.dart
|   |   |   `-- month_grid_test.dart
|   |   |-- settings
|   |   |   `-- theme_cubit_test.dart
|   |   |-- statistics
|   |   |   |-- chart_adapters_test.dart
|   |   |   |-- statistics_calculator_test.dart
|   |   |   |-- statistics_cubit_test.dart
|   |   |   |-- statistics_repository_test.dart
|   |   |   |-- statistics_screen_test.dart
|   |   |   |-- statistics_view_test.dart
|   |   |   |-- stats_charts_test.dart
|   |   |   |-- stats_period_test.dart
|   |   |   `-- task_ranking_test.dart
|   |   `-- tasks
|   |       |-- daily_task_generator_test.dart
|   |       |-- day_plan_test.dart
|   |       |-- day_repository_limits_test.dart
|   |       |-- day_repository_test.dart
|   |       |-- hive_adapters_test.dart
|   |       |-- recurring_task_test.dart
|   |       |-- recurring_tasks_cubit_errors_test.dart
|   |       |-- recurring_tasks_cubit_test.dart
|   |       |-- task_tile_test.dart
|   |       |-- today_cubit_test.dart
|   |       `-- today_view_test.dart
|   |-- helpers
|   |   |-- calendar_seed.dart
|   |   |-- day_harness.dart
|   |   |-- in_memory_repositories.dart
|   |   |-- plan_builder.dart
|   |   |-- stats_fixture.dart
|   |   `-- widget_helpers.dart
|   |-- integration
|   |   `-- full_workflow_test.dart
|   `-- responsive
|       `-- screens_responsive_test.dart
|-- analysis_options.yaml
|-- pubspec.yaml
`-- README.md
```
