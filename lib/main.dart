import 'package:flutter/material.dart';

import 'ui/screen/main_screen.dart';

void main() {
  runApp(const PeriodTrackerApp());
}

class PeriodTrackerApp extends StatelessWidget {
  const PeriodTrackerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Period Tracker',
    debugShowCheckedModeBanner: false,
    home: MainScreen(),
  );
}
