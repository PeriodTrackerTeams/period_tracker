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
    Color backgroundColor = Colors.transparent;
    Color textColor = colorScheme.onSurface;

    if (isSelected) {
      backgroundColor = colorScheme.primary;
      textColor = colorScheme.onPrimary;
    } else if (isPeriod) {
      backgroundColor = colorScheme.secondaryContainer;
      textColor = colorScheme.onSecondaryContainer;
    } else if (isPredictedPeriod) {
      backgroundColor = colorScheme.primaryContainer;
      textColor = colorScheme.onPrimaryContainer;
    } else if (isFertile) {
      backgroundColor = colorScheme.tertiaryContainer;
      textColor = colorScheme.onTertiaryContainer;
    }

    if (!isInCurrentMonth) {
      textColor = colorScheme.onSurfaceVariant.withValues(alpha: 0.5);
    }

    return Semantics(
      label: MaterialLocalizations.of(context).formatFullDate(date),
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
                date.day.toString(),
                style: TextStyle(
                  color: textColor,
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
