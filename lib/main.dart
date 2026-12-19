import 'package:flutter/material.dart';

import 'service/period_tracker_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Period Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE879A9)),
      ),
      home: const MyHomePage(title: 'Period Tracker'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final PeriodService _periodService = PeriodService();
  // final CyclePredictionService _predictionService = CyclePredictionService();
  int _counter = 0;

  Future<void> _pickPeriodDates() async {
    final now = DateTime.now();
    final start = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (!mounted || start == null) return;

    final end = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: start,
      lastDate: now,
    );
    if (!mounted || end == null) return;

    setState(() {
      _counter++;
      _periodService.addPeriod(start, end);
    });
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final periods = _periodService.getPeriods();
    // final prediction = _predictionService.predictNextPeriodDate(periods);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Next predicted period',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  //Text(
                  // prediction == null
                  //     ? 'Add a period to see a prediction'
                  //       : '${prediction.day}/${prediction.month}/${prediction.year}',
                  //style: Theme.of(context).textTheme.headlineSmall,
                  //),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Recent periods',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (periods.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No period entries yet'),
              ),
            ),
          for (final period in periods)
            Card(
              child: ListTile(
                leading: const Icon(Icons.favorite_outline),
                title: Text(
                  '${period.startDate.day}/${period.startDate.month}/${period.startDate.year}',
                ),
                subtitle: Text('${period.durationInDays} day(s)'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete',
                  onPressed: () => setState(() {
                    _periodService.deletePeriod(period.id);
                  }),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '$_counter',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _counter == 0 ? _incrementCounter : _pickPeriodDates,
        tooltip: 'Add period',
        child: const Icon(Icons.add),
      ),
    );
  }
}
