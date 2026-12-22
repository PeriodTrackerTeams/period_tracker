import 'package:flutter/material.dart';

import '../../service/period_tracker_service.dart';
import '../../service/dailyLog_service.dart';
import 'period_calender_screen.dart';
import 'cycle_calender_screen.dart';
import 'daily_log_screen.dart';
import 'cycle_history_screen.dart';

class MainScreen extends StatefulWidget {
  MainScreen({
    super.key,
    PeriodService? periodService,
    DailyLogService? dailyLogService,
  }) : periodService = periodService ?? PeriodService(),
       dailyLogService = dailyLogService ?? DailyLogService();
  final PeriodService periodService;
  final DailyLogService dailyLogService;
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      PeriodCalendarScreen(periodService: widget.periodService),
      CycleCalendarScreen(periodService: widget.periodService),
      DailyLogScreen(dailyLogService: widget.dailyLogService),
      CycleHistoryScreen(
        periodService: widget.periodService,
        dailyLogService: widget.dailyLogService,
      ),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Period',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Cycle',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note),
            label: 'Daily Log',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
