
import 'package:flutter/material.dart';
import '../../service/period_tracker_service.dart';
import '../../service/statistics_service.dart';
import '../../service/dailyLog_service.dart';
import 'widget/AppBarTitle.dart';
import 'widget/EmptyStateWidget.dart';

class CycleHistoryScreen extends StatelessWidget {
  const CycleHistoryScreen({super.key, required this.periodService, required this.dailyLogService});
  final PeriodService periodService;
  final DailyLogService dailyLogService;

  @override
  Widget build(BuildContext context) {
    final periods = periodService.getPeriods();
    final cycles = periodService.getCycles();
    final stats = StatisticsService(cycles, periods);
    final averageCycle = stats.calculateAverageCycleLength();
    final averagePeriod = stats.calculateAveragePeriodDuration();
    final logs = dailyLogService.getAllLogs();
    return Scaffold(
      appBar: AppBar(title: const AppBarTitle(title: 'Cycle History')),
      body: periods.isEmpty
        ? const EmptyStateWidget(title: 'No history yet', message: 'Your period and daily log history will appear here.')
        : ListView(padding: const EdgeInsets.all(16), children: [
          Text('Statistics', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (averageCycle == null || averagePeriod == null)
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Not enough data yet. Log at least three period start dates to calculate cycle averages.')))
          else Row(children: [
            Expanded(child: _statCard(context, 'Average cycle', '${averageCycle.round()} days')),
            const SizedBox(width: 8),
            Expanded(child: _statCard(context, 'Average period', '${averagePeriod.round()} days')),
          ]),
          const SizedBox(height: 20),
          Text('Period records', style: Theme.of(context).textTheme.titleLarge),
          ...periods.reversed.map((p) => Card(child: ListTile(
            leading: const Icon(Icons.water_drop_outlined),
            title: Text(MaterialLocalizations.of(context).formatMediumDate(p.startDate)),
            subtitle: Text('${MaterialLocalizations.of(context).formatMediumDate(p.endDate)} · ${p.durationInDays} days'),
          ))),
          const SizedBox(height: 20),
          Text('Daily logs', style: Theme.of(context).textTheme.titleLarge),
          if (logs.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('No daily logs saved yet.')),
          ...logs.map((log) => Card(child: ListTile(
            leading: const Icon(Icons.notes),
            title: Text(MaterialLocalizations.of(context).formatMediumDate(log.date)),
            subtitle: Text('Symptoms: ${log.symptoms.isEmpty ? 'None' : log.symptoms.join(', ')}\nMood: ${log.moods.isEmpty ? 'None' : log.moods.join(', ')}'),
            isThreeLine: true,
          ))),
        ]),
    );
  }

  Widget _statCard(BuildContext context, String title, String value) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 8), Text(value, style: Theme.of(context).textTheme.titleLarge)])));
}
