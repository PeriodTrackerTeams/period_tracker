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
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB86B83)),
      useMaterial3: true,
    ),
    home: MainScreen(),
  );
}
