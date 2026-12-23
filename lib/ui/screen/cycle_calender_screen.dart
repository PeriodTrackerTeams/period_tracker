import 'package:flutter/material.dart';

import '../../service/period_tracker_service.dart';
import '../../service/cycle_prediction_service.dart';
import '../../service/statistics_service.dart';
import 'widget/CalenderGrid.dart';
import 'widget/CalenderHeader.dart';
import 'widget/CalenderLegendItem.dart';

class CycleCalendarScreen extends StatefulWidget {
  const CycleCalendarScreen({super.key, required this.periodService});
  final PeriodService periodService;

  @override
  State<CycleCalendarScreen> createState() => _CycleCalendarScreenState();
}

class _CycleCalendarScreenState extends State<CycleCalendarScreen> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selectedDate = DateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final cycles = widget.periodService
        .getCycles(); // Fetch cycles from period_tracker_service.dart
    final periods = widget.periodService
        .getPeriods(); // Fetch periods from the period_tracker_service.dart
    final prediction = CyclePredictionService(
      //create instance of prediction service with cycles and statistics service
      cycles,
      StatisticsService(cycles, periods),
    );
    final predictedPeriod = prediction.predictPeriodRange(); //Predict next period range from cycle_prediction_service.dart
    final fertileDays = prediction.predictFertileWindow(); //Predict fertile window range from cycle_prediction_service.dart
    String formatRange(List<DateTime>? range) {
      if (range == null) return 'Not enough data yet. Log more periods.'; //if range is null, return message
      return '${range[0].day}/${range[0].month}/${range[0].year} - ' //format range as DD/MM/YYYY - DD/MM/YYYY
          '${range[1].day}/${range[1].month}/${range[1].year}';
    }

    bool inRange(DateTime date, List<DateTime>? range) {
      // Check if a date is within a given range
      if (range == null) return false; //if range is null, return false
      return !date.isBefore(range[0]) && !date.isAfter(range[1]); //check if date is before or after range, return true if within range
    }

    final today = DateUtils.dateOnly(
      DateTime.now(),
    ); // Get today's date without time component
    const loggedColor = Color(0xFFD6336C);
    const predictedColor = Color(0xFFFF4081);
    const fertileColor = Color(0xFFFFB6C1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cycle Calendar'),
        backgroundColor: const Color(0xFFFFB6C1),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CalenderHeader(
            // Display the calendar header
            month: month,
            onPrevious: () =>
                setState(() => month = DateTime(month.year, month.month - 1)),
            onNext: () =>
                setState(() => month = DateTime(month.year, month.month + 1)),
          ),
          CalenderGrid(
            // Display the calendar grid with day tiles
            month: month,
            dayBuilder: (context, date) {
              final logged = periods.any(
                // Check if the date is logged as a period
                (period) =>
                    !date.isBefore(period.startDate) &&
                    !date.isAfter(period.endDate),
              );
              final predicted = !logged && inRange(date, predictedPeriod); // Check if the date is predicted as a period (only if not logged)
              final fertile =
                  !logged && !predicted && inRange(date, fertileDays); // Check if the date is within the fertile window (only if not logged or predicted)
              final isSelected = DateUtils.isSameDay(date, selectedDate);

              return Padding(
                padding: const EdgeInsets.all(3),
                child: Material(
                  color: isSelected || predicted
                      ? predictedColor
                      : logged
                      ? loggedColor
                      : fertile
                      ? fertileColor
                      : Colors.transparent,
                  shape: CircleBorder(
                    side: DateUtils.isSameDay(date, today)
                        ? const BorderSide(color: Color(0xFFD6336C), width: 1.5)
                        : BorderSide.none,
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => selectedDate = date),
                    child: Center(
                      child: Text(
                        '${date.day}',
                        style: TextStyle(
                          color: isSelected || logged || predicted ? Colors.white : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : null,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Calendar guide',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              CalenderLegendItem(
                color: loggedColor,
                label: 'Logged period',
              ), // Legend item for logged period
              CalenderLegendItem(
                color: predictedColor,
                label: 'Predicted period',
              ),
              CalenderLegendItem(
                color: fertileColor,
                label: 'Fertile window',
              ), // Legend item for fertile window
            ],
          ),
          const SizedBox(height: 16),
          if (prediction.hasIrregularCycles()) // Check if the user has irregular cycles and display a warning card if true
            Card(
              color: const Color(0xFFFFF3CD),
              child: ListTile(
                leading: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFF8A5A00),
                ),
                title: const Text('Irregular cycle'),
                subtitle: const Text(
                  'Your cycle lengths vary. Predictions may be less accurate.',
                ),
              ),
            ),
          Card(
            // Display a card for the next predicted period
            color: const Color(0xFFFFF5F8),
            child: ListTile(
              leading: const Icon(
                Icons.calendar_month,
                color: Color(0xFFD6336C),
              ),
              title: const Text('Next predicted period'),
              subtitle: Text(formatRange(predictedPeriod)),
            ),
          ),
          Card(
            // Display a card for the estimated fertile window
            color: const Color(0xFFFFF5F8),
            child: ListTile(
              leading: const Icon(Icons.spa, color: Color(0xFFD6336C)),
              title: const Text('Estimated fertile window'),
              subtitle: Text(formatRange(fertileDays)),
            ),
          ),
        ],
      ),
    );
  }
}