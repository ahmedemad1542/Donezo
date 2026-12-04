import 'package:flutter/material.dart';
import 'package:daily_tasks/core/utils/date_labels.dart';
import 'package:daily_tasks/features/calendar/model/calendar_bounds.dart';

Future<DateTime?> showMonthYearPicker(
  BuildContext context, {
  required DateTime initial,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => _MonthYearSheet(initial: initial),
  );
}

class _MonthYearSheet extends StatefulWidget {
  const _MonthYearSheet({required this.initial});

  final DateTime initial;

  @override
  State<_MonthYearSheet> createState() => _MonthYearSheetState();
}

class _MonthYearSheetState extends State<_MonthYearSheet> {
  late int _year = widget.initial.year;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  tooltip: 'Previous year',
                  onPressed: _year > CalendarBounds.first.year
                      ? () => setState(() => _year--)
                      : null,
                ),
                SizedBox(
                  width: 96,
                  child: Text(
                    '$_year',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  tooltip: 'Next year',
                  onPressed: _year < CalendarBounds.last.year
                      ? () => setState(() => _year++)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (var month = DateTime.january;
                    month <= DateTime.december;
                    month++)
                  ChoiceChip(
                    label: Text(DateLabels.monthShort(month)),
                    selected: _year == widget.initial.year &&
                        month == widget.initial.month,
                    onSelected: (_) =>
                        Navigator.of(context).pop(DateTime(_year, month)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
