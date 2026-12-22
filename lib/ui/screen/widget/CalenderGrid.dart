import 'package:flutter/material.dart';

class CalenderGrid extends StatelessWidget {
  const CalenderGrid({
    super.key,
    required this.month,
    required this.dayBuilder,
    this.mondayFirst = true,
    this.showAdjacentMonthDays = false,
  });

  final DateTime month;
  final Widget Function(BuildContext context, DateTime date) dayBuilder;
  final bool mondayFirst;
  final bool showAdjacentMonthDays;

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(month.year, month.month);
    final leadingDays = mondayFirst
        ? firstOfMonth. weekday - DateTime.monday
        : firstOfMonth.weekday % DateTime.daysPerWeek;
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final cellCount =
        ((leadingDays + daysInMonth + DateTime.daysPerWeek - 1) ~/
            DateTime.daysPerWeek) *
        DateTime.daysPerWeek;
    final rowCount = cellCount ~/ DateTime.daysPerWeek;
    final localizations = MaterialLocalizations.of(context);
    final weekdayNames = localizations.narrowWeekdays;
    final orderedWeekdays = mondayFirst
        ? [...weekdayNames.skip(1), weekdayNames.first]
        : weekdayNames;

    return Column(
      children: [
        Row(
          children: [
            for (final weekday in orderedWeekdays)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      weekday,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(
          height: rowCount * 48,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: DateTime.daysPerWeek,
              mainAxisExtent: 48,
            ),
            itemCount: cellCount,
            itemBuilder: (context, index) {
              final date = firstOfMonth.add(
                Duration(days: index - leadingDays),
              );
              final isInCurrentMonth =
                  date.year == month.year && date.month == month.month;

              if (!isInCurrentMonth && !showAdjacentMonthDays) {
                return const SizedBox.shrink();
              }

              return dayBuilder(context, date);
            },
          ),
        ),
      ],
    );
  }
}
