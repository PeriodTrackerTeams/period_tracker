import 'package:flutter/material.dart';

class CalenderDayTile extends StatelessWidget {
  const CalenderDayTile({
    super.key,
    required this.date,
    this.isInCurrentMonth = true,
    this.isToday = false,
    this.isPeriod = false,
    this.isPredictedPeriod = false,
    this.isFertile = false,
    this.isSelected = false,
    this.onTap,
  });

  final DateTime date;
  final bool isInCurrentMonth;
  final bool isToday;
  final bool isPeriod;
  final bool isPredictedPeriod;
  final bool isFertile;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = switch ((
      isSelected,
      isPeriod,
      isPredictedPeriod,
      isFertile,
    )) {
      (true, _, _, _) => colorScheme.primary,
      (_, true, _, _) => colorScheme.secondaryContainer,
      (_, _, true, _) => colorScheme.primaryContainer,
      (_, _, _, true) => colorScheme.tertiaryContainer,
      _ => Colors.transparent,
    };
    final foregroundColor = switch ((
      isSelected,
      isPeriod,
      isPredictedPeriod,
      isFertile,
    )) {
      (true, _, _, _) => colorScheme.onPrimary,
      (_, true, _, _) => colorScheme.onSecondaryContainer,
      (_, _, true, _) => colorScheme.onPrimaryContainer,
      (_, _, _, true) => colorScheme.onTertiaryContainer,
      _ => colorScheme.onSurface,
    };
    final dateLabel = MaterialLocalizations.of(context).formatFullDate(date);

    return Semantics(
      label: dateLabel,
      button: onTap != null,
      selected: isSelected,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: backgroundColor,
          shape: CircleBorder(
            side: BorderSide(
              color: isToday ? colorScheme.primary : Colors.transparent,
              width: isToday ? 1.5 : 0,
            ),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Center(
              child: Text(
                '${date.day}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isInCurrentMonth
                      ? foregroundColor
                      : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  fontWeight: isSelected ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
