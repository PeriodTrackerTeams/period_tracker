import 'package:flutter/material.dart';
import 'package:period_tracker/ui/screen/period_calender_screen.dart';

import '../../service/dailyLog_service.dart';
import '../../service/period_tracker_service.dart';
import 'cycle_calender_screen.dart';
import 'cycle_history_screen.dart';
import 'daily_log_screen.dart';


class MainScreen extends StatefulWidget {
  MainScreen({super.key});

  final PeriodService periodService = PeriodService(); //create instance of period tracker service to manage period data
  late final DailyLogService dailyLogService = DailyLogService(
    //create instance of daily log service to manage daily logs
    periodService: periodService, //Pass periodService instance
  );

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0; //selectIndex to keep track of the currently selected tab in the bottom navigation bar

  @override
  Widget build(BuildContext context) {
    final screens = [
      //widgets in each screen
      PeriodCalendarScreen(
        periodService: widget.periodService,
        dailyLogService: widget.dailyLogService,
      ),
      CycleCalendarScreen(periodService: widget.periodService),
      DailyLogScreen(dailyLogService: widget.dailyLogService),
      CycleHistoryScreen(
        periodService: widget.periodService,
        dailyLogService: widget.dailyLogService,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: screens), //IndexedStack widget to display the currently selected screen based on the selectedIndex value
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFD6336C),
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Periods',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.spa), label: 'Cycle'),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_note),
            label: 'Daily Log',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}
