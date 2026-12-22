import 'package:flutter/material.dart';

import '../../service/period_tracker_service.dart';
import '../../service/cycle_prediction_service.dart';
import '../../service/statistics_service.dart';
import 'widget/AppBarTitle.dart';
import 'widget/CalenderDayTile.dart';
import 'widget/CalenderGrid.dart';
import 'widget/CalenderHeader.dart';
import 'widget/CalenderLegendItem.dart';
import 'widget/EmptyStateWidget.dart';
import 'widget/WarningMessageWidget.dart';

class CycleCalendarScreen extends StatefulWidget {
  const CycleCalendarScreen({super.key, required this.periodService});
  final PeriodService periodService;
  @override
  State<CycleCalendarScreen> createState() => _CycleCalendarScreenState();
}

class _CycleCalendarScreenState extends State<CycleCalendarScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  @override
  Widget build(BuildContext context) {
    final periods = widget.periodService.getPeriods();
    final hasUnusualPeriod = periods.any((period) => period.isUnusualDuration);
    final cycles = widget.periodService.getCycles();
    final prediction = CyclePredictionService(
      cycles,
      StatisticsService(cycles, periods),
    );
    final predicted = prediction.predictPeriodRange();
    final fertile = prediction.predictFertileWindow();
    final colors = Theme.of(context).colorScheme;
    bool inRange(DateTime date, List<DateTime>? range) =>
        range != null && !date.isBefore(range[0]) && !date.isAfter(range[1]);
    return Scaffold(
      appBar: AppBar(title: const AppBarTitle(title: 'Cycle Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (periods.isEmpty)
            const EmptyStateWidget(
              title: 'Not enough cycle data',
              message:
                  'Log your period dates to start viewing cycle information.',
              icon: Icons.insights_outlined,
            )
          else ...[
            if (hasUnusualPeriod) ...[
              const WarningMessageWidget(
                title: 'Unusually long period',
                message: 'A logged period is longer than 15 days. Please check the dates.',
              ),
              const SizedBox(height: 12),
            ],
            CalenderHeader(
              month: _month,
              onPrevious: () => setState(
                () => _month = DateTime(_month.year, _month.month - 1),
              ),
              onNext: () => setState(
                () => _month = DateTime(_month.year, _month.month + 1),
              ),
            ),
            const SizedBox(height: 12),
            CalenderGrid(
              month: _month,
              dayBuilder: (context, date) {
                final logged = periods.any(
                  (p) =>
                      !date.isBefore(p.startDate) && !date.isAfter(p.endDate),
                );
                return CalenderDayTile(
                  date: date,
                  isToday: DateUtils.isSameDay(date, DateTime.now()),
                  isPeriod: logged,
                  isPredictedPeriod: !logged && inRange(date, predicted),
                  isFertile:
                      !logged &&
                      !inRange(date, predicted) &&
                      inRange(date, fertile),
                );
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                CalenderLegendItem(
                  color: colors.secondaryContainer,
                  label: 'Logged period',
                ),
                CalenderLegendItem(
                  color: colors.primaryContainer,
                  label: 'Predicted period',
                ),
                CalenderLegendItem(
                  color: colors.tertiaryContainer,
                  label: 'Fertile window',
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (predicted == null || fertile == null)
              const WarningMessageWidget(
                message: 'More complete cycle records are needed before predictions can be shown.',
                title: 'Insufficient data',
              )
            else ...[
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Next predicted period'),
                  subtitle: Text(
                    '${MaterialLocalizations.of(context).formatMediumDate(predicted[0])} – ${MaterialLocalizations.of(context).formatMediumDate(predicted[1])}',
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.spa_outlined),
                  title: const Text('Estimated fertile window'),
                  subtitle: Text(
                    '${MaterialLocalizations.of(context).formatMediumDate(fertile[0])} – ${MaterialLocalizations.of(context).formatMediumDate(fertile[1])}',
                  ),
                ),
              ),
            ],
            if (prediction.hasIrregularCycles()) ...[
              const SizedBox(height: 12),
              const WarningMessageWidget(
                title: 'Irregular cycle pattern',
                message: 'Your recorded cycle lengths vary. Predictions may be less reliable.',
              ),
            ],
          ],
        ],
      ),
    );
  }
}
