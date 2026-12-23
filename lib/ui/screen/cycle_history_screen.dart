import 'package:flutter/material.dart';

import '../../service/period_tracker_service.dart';
import '../../service/dailyLog_service.dart';
import '../../service/statistics_service.dart';

class CycleHistoryScreen extends StatelessWidget { //widget to display cycle history and statistics
  const CycleHistoryScreen({
    super.key,
    required this.periodService,
    required this.dailyLogService,
  });

  final PeriodService periodService;
  final DailyLogService dailyLogService;

  @override
  Widget build(BuildContext context) {
    final periods = periodService.getPeriods(); // Fetch periods from period_tracker_service.dart
    final cycles = periodService.getCycles(); // Fetch cycles from period_tracker_service.dart
    final statistics = StatisticsService(cycles, periods); //create instance of statistics service with cycles and periods
    final averageCycle = statistics.calculateAverageCycleLength(); //Calculate average cycle length from statistics_service.dart
    final averagePeriod = statistics.calculateAveragePeriodDuration(); //Calculate average period duration from statistics_service.dart
    final logs = dailyLogService.getAllLogs(); // Fetch daily logs from dailyLog_service.dart

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cycle History'),
        backgroundColor: const Color(0xFFFFB6C1),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Statistics',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Card( // Display a card for the average cycle length
            color: const Color(0xFFFFE4EC),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Average cycle length',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text( // Display the average cycle length or a message if not enough data
                    averageCycle == null 
                        ? 'Not enough data yet'
                        : '${averageCycle.round()} days',
                    style: TextStyle(
                      fontSize: averageCycle == null ? 16 : 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFD6336C),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card( // Display a card for the average period duration
            color: const Color(0xFFFFE4EC),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Average period duration',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text( // Display the average period duration or a message if not enough data
                    averagePeriod == null
                        ? 'Not enough data yet'
                        : '${averagePeriod.round()} days',
                    style: TextStyle(
                      fontSize: averagePeriod == null ? 16 : 28, 
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFD6336C),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!statistics.hasEnoughData()) // Check if there is enough data to calculate averages and display a message if not
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text(
                'Log at least three period start dates to calculate cycle averages.',
              ),
            ),
          const SizedBox(height: 20),
          const Text(
            'Period history',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          if (periods.isEmpty) const Text('No periods recorded yet.'), // Display a message if there are no periods recorded
          for (final period in periods) // Loop through each period and display its start date and duration in a card
            Card(
              child: ListTile(
                title: Text(
                  '${period.startDate.day}/${period.startDate.month}/${period.startDate.year}', // Display the start date of the period in DD/MM/YYYY format
                ),
                subtitle: Text('${period.durationInDays} days'),
              ),
            ),
          const SizedBox(height: 20),
          const Text(
            'Daily log history',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          if (logs.isEmpty) const Text('No daily logs recorded yet.'), // Display a message if there are no daily logs recorded
          for (final log in logs) // Loop through each daily log and display its date, symptoms, and moods in a card
            Card(
              child: ListTile(
                title: Text(
                  '${log.date.day}/${log.date.month}/${log.date.year}', // Display the date of the daily log in DD/MM/YYYY format
                ),
                subtitle: Text(
                  'Symptoms: ${log.symptoms.join(', ')}\nMood: ${log.moods.join(', ')}', //join symptoms and moods lists into a comma-separated string
                ),
              ),
            ),
        ],
      ),
    );
  }
}
