# Daily Tasks

A daily task planner built around recurring task templates. Templates generate independent task instances for each day, a day is planned, started and finished, and the saved history feeds a calendar and statistics.

## Features

- Recurring tasks: create, edit, delete, enable and disable, daily or selected weekdays, optional end date.
- Daily planning: recurring tasks are generated once per day without duplicates, extra tasks can be added, edited and removed until Save & Start Day locks the structure.
- Task completion with animated progress, live counts and a Finish Day summary.
- Calendar with indicators for completed, partial, no completed and unplanned days, and a history view for any date.
- Weekly and monthly statistics with rankings and charts.
- Light, dark and system themes, phone and tablet layouts, animated splash, friendly error handling.

## Setup

1. Create the platform folders in a scratch directory:
   `flutter create --org com.example --project-name daily_tasks --platforms android,ios daily_tasks_shell`
2. Copy `android/` and `ios/` from `daily_tasks_shell` into this project. Do not copy anything else.
3. Run `flutter pub get`.
4. Run `dart run flutter_launcher_icons`.
5. Run `flutter analyze` and `flutter test`.
6. Run `flutter run`.

## Documentation

- `docs/ARCHITECTURE.md`: layers, data model, day lifecycle, generation rules, calendar, statistics, error handling, UI system and tests.
- `docs/PROJECT_STRUCTURE.md`: full file tree.
