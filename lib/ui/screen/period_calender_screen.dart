import 'package:flutter/material.dart';

import '../../model/dailylog.dart';
import '../../model/periodEntry.dart';
import '../../service/dailyLog_service.dart';
import '../../service/period_tracker_service.dart';
import 'delete_period_dialog.dart';
import 'manage_period_screen.dart';
import 'widget/CalenderGrid.dart';
import 'widget/CalenderHeader.dart';
import 'widget/CalenderLegendItem.dart';

class PeriodCalendarScreen extends StatefulWidget {
  const PeriodCalendarScreen({
    super.key,
    required this.periodService,
    this.dailyLogService,
  });

  final PeriodService periodService; //create instance of period tracker service to manage period data
  final DailyLogService?
  dailyLogService; //create instance of daily log service to manage daily logs

  @override
  State<PeriodCalendarScreen> createState() => _PeriodCalendarScreenState();
}

class _PeriodCalendarScreenState extends State<PeriodCalendarScreen> {
  DateTime month = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ); // Initialize the month to the current year and month
  DateTime selectedDate = DateUtils.dateOnly(
    DateTime.now(),
  ); // Initialize the selectedDate to today's date without time component

  bool isPeriodDay(DateTime date, PeriodEntry period) {
    // Check if a given date falls within a period entry's start and end dates
    return !date.isBefore(period.startDate) && !date.isAfter(period.endDate); // Return true if the date is not before the start date and not after the end date of the period entry
  }

  void openPeriodForm([PeriodEntry? period]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ManagePeriodScreen(
          periodService: widget.periodService,
          period: period,
          initialDate: period == null ? selectedDate : null,
        ),
      ),
    ).then((_) {
      // what is this .then((_) and what does it do?
      // This .then((_) is a callback that is executed when the ManagePeriodScreen is popped from the navigation stack.
      // The (_) parameter represents the value returned by the ManagePeriodScreen, but in this case, it's not used.
      setState(() {});
    });
  }

  void deletePeriod(PeriodEntry period) {
    showDialog<bool>(
      context: context,
      builder: (context) => DeletePeriodDialog(),
    ).then((answer) {
      if (answer == true) {
        widget.periodService.deletePeriod(period.id);
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final periods = widget.periodService.getPeriods(); // Fetch the list of periods from the period tracker service
    final dailyLog = widget.dailyLogService?.getLog(selectedDate); // Fetch the daily log for the selected date from the daily log service, if available
    PeriodEntry? selectedPeriod; // Initialize a variable to hold the selected period entry, if any

    for (final period in periods) {
      if (isPeriodDay(selectedDate, period)) {
        // Check if the selected date falls within any of the logged periods
        selectedPeriod = period;
      }
    }

    final today = DateUtils.dateOnly(
      DateTime.now(),
    ); // Get today's date without the time component for comparison
    final isSelectedDateInFuture = selectedDate.isAfter(
      today,
    ); // Check if the selected date is in the future compared to today's date
    final unusualPeriods =
        periods // Filter the periods to only include those with unusual durations
            .where((period) => period.isUnusualDuration)
            .toList();
    const loggedColor = Color(0xFFD6336C);

    return Scaffold(
      appBar: AppBar(
        leading:
            selectedPeriod ==
                null // If no period is selected, display a back button to return to today's date; otherwise, do not display a leading widget
            ? null
            : IconButton(
                tooltip:
                    'Back to today', // Display a tooltip for the back button
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    selectedDate = today;
                    month = DateTime(today.year, today.month);
                  });
                },
              ),
        title: const Text('Period Calendar'),
        backgroundColor: const Color(0xFFFFB6C1),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CalenderHeader(
            month: month,
            onPrevious: () =>
                setState(() => month = DateTime(month.year, month.month - 1)),
            onNext: () =>
                setState(() => month = DateTime(month.year, month.month + 1)),
          ),
          CalenderGrid(
            month: month,
            dayBuilder: (context, date) {
              final isFuture = date.isAfter(
                today,
              ); // Check if the date is in the future compared to today's date
              final isLoggedPeriod = periods.any(
                //
                (period) => isPeriodDay(date, period),
              );

              final isSelected = DateUtils.isSameDay(date, selectedDate);

              return Opacity(
                opacity: isFuture ? 0.4 : 1, // Fade out future dates
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Material(
                    color: isSelected
                        ? const Color(0xFFFF4081)
                        : isLoggedPeriod
                        ? loggedColor
                        : Colors.transparent,
                    shape: CircleBorder(
                      side: DateUtils.isSameDay(date, today)
                          ? const BorderSide(color: Color(0xFFD6336C), width: 1.5)
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: isFuture // Future dates cannot be selected
                          ? null
                          : () => setState(() => selectedDate = date),
                      child: Center(
                        child: Text(
                          '${date.day}',
                          style: TextStyle(
                            color: isSelected || isLoggedPeriod ? Colors.white : Colors.black87,
                            fontWeight: isSelected ? FontWeight.bold : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          const CalenderLegendItem(color: loggedColor, label: 'Logged period'),
          const SizedBox(height: 16),
          if (periods.isEmpty) // If there are no logged periods, display a message to add a period
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No periods logged yet. Tap Add period to begin.'),
              ),
            )
          else if (selectedPeriod != null) // If a period is selected, display its details in a card with options to edit or delete
            Card(
              child: ListTile(
                title: const Text('Period entry'),
                subtitle: Text(
                  '${selectedPeriod.startDate.day}/${selectedPeriod.startDate.month}/${selectedPeriod.startDate.year} - '
                  '${selectedPeriod.endDate.day}/${selectedPeriod.endDate.month}/${selectedPeriod.endDate.year}',
                ),
                trailing: Row(
                  // Display edit and delete buttons for the selected period entry
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit period',
                      icon: const Icon(Icons.edit),
                      onPressed: () => openPeriodForm(selectedPeriod),
                    ),
                    IconButton(
                      tooltip: 'Delete period',
                      icon: const Icon(Icons.delete),
                      onPressed: () => deletePeriod(selectedPeriod!),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: ListTile(
                title: const Text('No period recorded'),
                subtitle: Text(
                  'Selected date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                ),
              ),
            ),
          if (unusualPeriods.isNotEmpty)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Card(
                  color: const Color(0xFFFFF3CD),
                  child: ListTile(
                    leading: const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFF8A5A00),
                    ),
                    title: const Text('Long period warning'),
                    subtitle: Text(
                      unusualPeriods.length == 1
                          ? 'A logged period lasted more than 15 days. This warning stays here until the period is edited or deleted.'
                          : '${unusualPeriods.length} logged periods lasted more than 15 days. This warning stays here until those periods are edited or deleted.',
                    ),
                  ),
                ),
              ],
            ),
          if (dailyLog != null)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                _DailyLogCard(log: dailyLog),
              ],
            ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD6336C),
              foregroundColor: Colors.white,
            ),
            onPressed: isSelectedDateInFuture ? null : () => openPeriodForm(), // Disable the button if the selected date is in the future; otherwise, open the period form to add a new period entry
            child: const Text('Add period'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Period history',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          for (final period in periods)
            Card(
              child: ListTile( 
                title: Text(
                  'Period: ${period.startDate.day}/${period.startDate.month} - '
                  '${period.endDate.day}/${period.endDate.month}',
                ),
                subtitle: Text('${period.durationInDays} days'),
                onTap: () {
                  setState(() {
                    selectedDate = period.startDate;
                    month = DateTime(
                      period.startDate.year,
                      period.startDate.month,
                    );
                  });
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DailyLogCard extends StatelessWidget {
  const _DailyLogCard({required this.log});

  final DailyLog log;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text('${log.date.day}/${log.date.month}/${log.date.year}'),
        subtitle: Text( // Display the symptoms and mood from the daily log, or indicate if they are not logged
          'Symptoms: ${log.symptoms.isEmpty ? 'Not logged' : log.symptoms.join(', ')}\n'
          'Mood: ${log.moods.isEmpty ? 'Not logged' : log.moods.join(', ')}',
        ),
      ),
    );
  }
}