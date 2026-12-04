# Architecture

## Layers

Each feature folder under `lib/features` uses the same layout:

- `model`: immutable entities, value objects, exceptions and their Hive adapters.
- `repository`: abstract interface plus a Hive implementation. The only layer that touches storage. Workflow rules that span several boxes live here.
- `states`: Cubit state classes.
- `cubit`: presentation logic. Calls repositories, validates user input, emits states.
- `screen`: one widget per route. Reads state and forwards user intent to a cubit. Owns dialogs and sheets only.
- `widgets`: reusable feature widgets with no knowledge of cubits.

Shared code lives in `lib/core`: constants, dependency injection, router, storage initialisation, themes, utilities and widgets used by more than one feature.

Dependencies point inward only: screen depends on cubit and widgets, cubit depends on repository interfaces, repositories depend on models. GetIt resolves interfaces to Hive implementations.

## Data models

| Model | Feature | Key | Purpose |
| --- | --- | --- | --- |
| RecurringTask | tasks | id | Template that describes how a task repeats |
| DailyTask | tasks | id | One task on one calendar day, independent of its template |
| DailyRecord | tasks | dateKey | Lifecycle of one day: generated, started, finished |

Non-persisted models: statistics models (`StatsPeriod`, `PeriodStatistics`, `DayStat`, `TaskStat`, `TaskRanking`, `ChartAxis`), calendar models (`DaySummary`, `MonthSummary`, `DayIndicator`, `DayTiming`, `CalendarBounds`), `DayPlan` (a record plus its tasks with derived counts and permissions), `DayStatus`, `RecurringTaskInput`, `DayWorkflowException`.

### RecurringTask

`id`, `title`, `notes`, `recurrenceType` (daily or weekly), `weekdays` (1 Monday to 7 Sunday), `startDate`, `endDate` (optional), `isActive`, `createdAt`. `occursOn(date)` is the single rule deciding whether the template produces a task on a date.

### DailyTask

`id`, `templateId` (nullable), `dateKey`, `title`, `notes`, `isCompleted`, `completedAt`, `sortOrder`, `createdAt`.

Title and notes are copied from the template at generation time. Nothing is read from the template afterwards, so editing, disabling or deleting a template never changes existing days. Template instances have the id `<dateKey>_<templateId>`. Tasks added by hand have a null `templateId` and the id `<dateKey>_m_<uniqueId>`.

### DailyRecord

`dateKey`, `generatedAt`, `startedAt`, `finishedAt`, `removedTemplateIds`.

Status is derived, never stored: finished when `finishedAt` is set, active when only `startedAt` is set, otherwise planning. `removedTemplateIds` remembers template tasks the user deleted while planning so they are not generated again.

### Relationships

- RecurringTask to DailyTask: one to many through `templateId`. A soft reference with no cascade.
- DailyRecord to DailyTask: one to many through `dateKey`.

Dates are stored as `yyyy-MM-dd` strings (`DateKeys`) so a day never shifts with time zone changes and string order equals chronological order.

## Day lifecycle

```
planning --Save & Start Day--> active --Finish Day--> finished
```

| Operation | planning | active | finished |
| --- | --- | --- | --- |
| Add, edit, delete task | allowed | structureLocked | structureLocked |
| Toggle completion | dayNotStarted | allowed | dayAlreadyFinished |
| Start day | allowed when at least one task exists | dayAlreadyStarted | dayAlreadyFinished |
| Finish day | dayNotStarted | allowed | dayAlreadyFinished |

All of these rules are enforced in `DayRepositoryImpl`, so the UI cannot bypass them. Each rejected call throws a `DayWorkflowException`; `TodayCubit` turns it into a message and leaves the plan unchanged.

## Template to daily instance generation

`DayRepository.loadDay(dateKey)` is the single entry point and is idempotent:

1. Any earlier day that was never finished is finished first, using its actual progress.
2. If the date has no DailyRecord, instances are generated and then the record is saved. If the app stopped between the two writes, the next load regenerates without duplicating, because existing ids are skipped.
3. If the record exists and is still in planning, the day is topped up: templates that now apply (for example one created after the day was first opened) are added, except those listed in `removedTemplateIds`. Existing ids are skipped, so nothing is duplicated and completion state is never reset.
4. Once the day has started, nothing is generated for it again.

`DailyTaskGenerator` holds the pure rule: active template, `occursOn(date)`, not excluded, id not already present. Missed days are not backfilled; only today is generated.

While the Today screen is in planning, `TodayCubit` listens to template changes and reloads, so a task created on the Recurring tab appears in today's plan immediately.

Finishing a day saves the record with `finishedAt`. Unfinished tasks stay exactly as they were, and every total is derived from the saved tasks when it is needed.

## Calendar and history

The calendar is read-only. It never writes, never generates tasks and never reads recurring task templates.

### Data flow

`HistoryRepository` is the only data source of the calendar feature:

- `getMonth(year, month)` runs one range query on `daily_records` and one on `daily_tasks` and returns a `MonthSummary`: a map from date key to `DaySummary` (status, total, completed) for the days that have a saved record. Days without a record are simply absent.
- `getDay(dateKey)` returns the saved record with its tasks as a `DayPlan`, or null when no record exists.
- `changes` merges the change streams of the record and task boxes.

`HistoryRepositoryImpl` depends only on the record and task repositories. It has no reference to templates or to the generator, so historical dates cannot be regenerated or recomputed from current templates. Tasks without a record (possible only if the app stopped between the two writes of a generation) are ignored.

### Indicators

| Indicator | Rule |
| --- | --- |
| completed | record has tasks and all are completed |
| partial | some but not all tasks are completed |
| none | record has tasks and none are completed |
| noPlan | no record, a record without tasks, or a plan that was never started |

The marker is filled when the day is finished and outlined when it is not, so unfinished days stay visible without a separate colour. A day whose plan was never started counts as having no saved plan because Save & Start Day is what saves the plan.

### Reads and caching

`CalendarCubit` keeps two in-memory caches, month summaries by `yyyy-MM` and day details by date key. Moving between months, revisiting a month and reselecting a day read nothing. The caches are cleared when the record or task boxes change, after which only the visible month and selected day are read again. Changes are coalesced so a burst of writes causes one refresh at a time, and results of superseded requests are discarded. Template changes are not observed, so editing templates never touches the calendar.

`refresh()` is called when the app resumes, which also picks up a new current date.

### Navigation

State holds the focused month, the selected date key, today's key, the focused month's summary, the selected day's detail and the navigation direction. Supported actions: previous and next month, jump to any month and year (month and year picker), select any date including future dates, go to today. The range is January 2020 to December 2100. Selecting a date in another month moves the calendar to that month; changing the month keeps the selected date.

### Presentation

- `CalendarPanel`: month header, weekday row, swipeable month grid, legend. The grid is a plain Flutter grid with Monday-first weeks, so there is no calendar package dependency.
- `DayHistoryPanel`: finished days show a summary card with completed and incomplete tasks. Unfinished days show a status chip ("Not finished" for past dates) and an explanatory notice. Days without data show an empty state worded for past, today and future dates.
- `CalendarView` switches to a side by side layout from 720 logical pixels of width, otherwise a single constrained column.
- Month changes slide and fade in the direction of travel; the history panel cross-fades when the selected date changes.
- Existing components are reused: `DayHeader`, `DayStatusChip`, `DayProgressCard`, `TaskSection`, `TaskTile` (read-only when no handlers are given) and `FeaturePlaceholder`.

## Statistics

Statistics are computed from saved history only. Nothing is written, and recurring task templates are never read.

### Data flow

`StatisticsRepositoryImpl.getPeriod(period)` runs one range query on `daily_records` and one on `daily_tasks` and passes both lists to `StatisticsCalculator`, a pure class with no storage access. The result is a `PeriodStatistics`. Every figure is derived from the same saved task data as the calendar and the day history, so they cannot disagree.

`StatisticsCubit` holds the selected period type (week or month), the period, the task ranking metric and a cache of `PeriodStatistics` by period key. Switching between weekly and monthly, moving between periods and changing the ranking metric read the database only for periods that are not cached. The cache is cleared when the record or task boxes change, using the same coalesced refresh as the calendar. Template changes are not observed.

### Which days count

A day is counted when its record is finished and it has at least one task. Days still in progress are excluded and reported as `inProgressDays`, so figures never change mid-day; the dashboard tells the user how many days are waiting to be finished. Plans that were never started, empty days and days without a record are ignored.

### Figures

| Figure | Definition |
| --- | --- |
| Completed / incomplete tasks | sums over counted days |
| Overall productivity | total completed divided by total tasks |
| Average daily completion | mean of each counted day's completion rate |
| Day ranking | rate descending, then more completed tasks, then more tasks, then earlier date |
| Best days | the first three ranked days that have at least one completed task |
| Most productive day | the first best day, or none when nothing was completed |

Overall productivity weighs every task equally, while the average gives each day equal weight, so they can differ.

### Recurring task analytics

Instances of counted days that have a `templateId` are grouped by that id. For each id: `scheduled` is the number of instances in the period, `completed` the number of completed instances, and the rate is completed divided by scheduled. The title is the one saved on the latest instance in the period, so renamed and deleted templates keep the names they had on those days and templates are never consulted. A task that has no instance in the period does not appear. Manual tasks are excluded.

`TaskRanking` orders tasks by completions (then percentage, then scheduled count, then title) or by percentage (then completions, and so on). It also provides the three most completed tasks, those with at least one completion, and up to three least completed tasks that do not overlap them.

### Presentation

- Period selector: weekly or monthly, previous and next period, and a shortcut back to the current period. Periods run Monday to Sunday or by calendar month and cannot go into the future.
- Summary tiles, then charts, then rankings. On widths of 900 logical pixels and above the day analytics and the task analytics sit in two columns.
- Charts use fl_chart through two reusable widgets: `StatsBarChart` and `StatsLineChart`. Both take plain data (label, value, tooltip), scroll horizontally when the data does not fit, take their colours from the theme and show tooltips.
- Weekly productivity is a bar chart of the seven days, monthly productivity a line over the finished days (at least two are needed), daily ranking a bar chart ordered from highest to lowest, and recurring tasks a bar chart of the top eight by the selected metric. Each chart has its own empty state.
- `RankedProgressTile` renders both the day ranking and the task ranking.

## Startup and error handling

`main.dart` only installs error handling and runs `AppBootstrap`. The bootstrap widget initialises storage and dependency injection while an animated splash is shown, keeps the splash for a minimum time so the animation completes, and cross-fades into the app. If initialisation fails it shows a friendly error with a retry button instead of crashing; `configureDependencies` and `HiveInitializer` are idempotent so a retry is safe. The splash uses fixed brand colours so it looks the same in light and dark mode and respects the reduced motion setting.

Error handling follows the layer that owns the failure:

- Repositories and the workflow validate input and throw `DayWorkflowException` for rule violations (locked days, empty or too long titles and notes, missing tasks, duplicate finishing). `TodayCubit` turns these and unexpected storage errors into a one-shot message that is shown as a snackbar while the plan stays on screen.
- `RecurringTasksCubit` validates input and returns a message for the form, which shows it inline; failed toggles and deletes emit the list again with a message instead of an error screen.
- Read failures in the calendar, statistics, recurring task and Today cubits produce a failure state that shows a retry view in place of the content.
- `ThemeCubit` reverts the selection if it cannot be saved.
- In release builds a friendly widget replaces the framework error widget.
- Missing data is never an error: days without records, empty statistics and empty lists show explanatory empty states.

Input limits live in `TaskLimits` (80 characters for titles, 300 for notes) and are enforced in the text fields and again in the cubit and repository.

## UI system and responsiveness

- `AppTheme.build` defines the Material 3 theme for both brightness modes: colour scheme from one seed colour, Inter typography with a tuned scale, buttons, navigation bar and rail, app bar, snackbars, bottom sheets and page transitions.
- Shared building blocks live in `core/widgets`: `AppCard`, `ContentWidth`, `LoadingView`, `ErrorRetryView`, `FeaturePlaceholder`, `SectionHeader`, `AnimatedProgressBar`, `EditDeleteMenu`, `RefreshTrigger` and the confirm dialog. `AppSpacing` holds the spacing and radius scale and `appInputDecoration` the text field style.
- ScreenUtil is initialised once in `App`. The `.s` extension scales an element size by the screen width relative to the 390 point design width, clamped between 0.85 and 1.15, so small phones shrink slightly and tablets do not blow up. Text is not scaled by screen size, so system text scaling keeps working.
- Layout decisions use `LayoutBuilder` and the shared `Breakpoints`: from 720 logical pixels the bottom bar becomes a navigation rail and the calendar shows the day history beside the grid, from 900 the statistics use two columns, and list screens are limited to a readable content width.
- `RefreshTrigger` wraps the app. It refreshes the Today, calendar and statistics cubits when the app resumes and shortly after midnight, so the current date never goes stale.
- Animations are short and purposeful: the splash, the cross-fade between startup states, animated progress bars, the completion check, the task card colour and strikethrough, month and date changes in the calendar, and page transitions. Completing a task gives a light haptic tick.
- Bloc rebuilds are limited with `buildWhen` where a message or unrelated field can change without affecting the view.

## Database design

Hive, three boxes, all keyed by string. Adapters are written by hand, so there is no code generation.

| Box | Key | Value | Type id |
| --- | --- | --- | --- |
| recurring_tasks | RecurringTask.id | RecurringTask | 2 |
| daily_tasks | DailyTask.id | DailyTask | 3 |
| daily_records | dateKey | DailyRecord | 4 |

`RecurrenceType` is type id 1.

Adapter format: a field count byte followed by pairs of field index byte and value. Fields are only appended with new indexes and readers fall back to defaults, so adding a field needs no migration. Type ids and field indexes are never reused.

- RecurringTask: 0 id, 1 title, 2 notes, 3 recurrenceType, 4 weekdays, 5 startDate, 6 endDate, 7 isActive, 8 createdAt.
- DailyTask: 0 id, 1 templateId, 2 dateKey, 3 title, 4 notes, 5 isCompleted, 6 completedAt, 7 sortOrder, 8 createdAt.
- DailyRecord: 0 dateKey, 1 generatedAt, 2 finishedAt, 3 startedAt, 4 removedTemplateIds.

Per-date queries filter box values, which is adequate for personal-scale data. An index box can be added later without changing repository interfaces.

SharedPreferences holds user settings only: `theme_mode`.

## Navigation

GoRouter with a `StatefulShellRoute.indexedStack` and five branches inside `AppShell`: Today, Calendar, Recurring, Statistics, Settings. The recurring task form routes (`/recurring/new`, `/recurring/:id/edit`) are top-level so they cover the navigation bar. 

## State management

`ThemeCubit`, `RecurringTasksCubit`, `TodayCubit`, `CalendarCubit` and `StatisticsCubit` are created once at the app root and shared by every screen. States are sealed classes (loading, loaded, failure). `TodayLoaded` carries an optional one-shot message for rejected actions.

## Tests

Business rules are tested against in-memory repositories (`test/helpers`) with an injected clock and id generator:

- `daily_task_generator_test`: which templates produce instances, idempotency, exclusions, ordering.
- `day_repository_test`: generation, independent days, historical preservation after template edit, disable and delete, planning edits, locking after start, finishing, duplicate finalisation, stale day closing.
- `today_cubit_test` and `recurring_tasks_cubit_test`: workflows, validation, messages, live refresh.
- `day_plan_test`: progress maths and status permissions.
- `hive_adapters_test`: binary round trips for every model.
- `full_workflow_test`: the complete user journey on real Hive storage in a temporary directory, including restarts.
- `screens_responsive_test`: every screen on small and large phones and on tablets in both themes, checking for layout errors.
- Core widget, bootstrap, shell, theme, scaling, refresh and tile tests.
- `calendar_models_test`: indicator rules, month lookups, supported range.
- `history_repository_test`: month and day queries, month boundaries, records without tasks, no generation for dates without a record, history unchanged by template edits, change stream.
- `calendar_cubit_test`: initial state, indicators from saved records, month and year navigation, bounds, date selection, read counts and caching, live refresh, template changes ignored, refresh on a new date.
- `month_grid_test`: cell count, Monday-first layout, indicator markers in light and dark, today and selected highlights, taps, accessibility labels, narrow screens.
- `calendar_navigation_widgets_test`: month header and month and year picker.
- `day_history_panel_test`: finished, unfinished and empty states, date switching.
- `calendar_view_test`: phone and tablet layouts, swipe and arrow navigation, month transition.
- `stats_period_test`: week and month boundaries, navigation across months and years, chart axes.
- `statistics_calculator_test`: weekly and monthly totals against sample historical records, rankings and tie-breaking, best days, recurring task counts, name preservation, exclusions, empty periods, inputs left unchanged.
- `task_ranking_test`: both metrics, tie-breaking and most and least completed highlights.
- `statistics_repository_test`: reading by period, history left untouched, no regeneration, a real day workflow with a renamed and a deleted template.
- `statistics_cubit_test`: period switching and navigation, bounds, metric changes, cached reads, live refresh, template changes ignored.
- `stats_charts_test` and `chart_adapters_test`: chart data, highlight colours, tooltips, scrolling, empty states, dark theme.
- `statistics_view_test` and `statistics_screen_test`: summary values, rankings, controls, empty states, phone and tablet layouts, transitions, end to end navigation.

## Dependencies

flutter_bloc and equatable (state), hive and hive_flutter (storage), shared_preferences (settings), get_it (injection), go_router (navigation), flutter_screenutil (responsive sizing), google_fonts (typography), fl_chart (charts). Dev: flutter_lints and flutter_launcher_icons. fl_chart was added in Phase 4; Phases 2 and 3 added no dependencies.
