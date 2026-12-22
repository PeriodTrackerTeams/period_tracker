import 'package:flutter/material.dart';

import '../../model/periodEntry.dart';
import '../../service/period_tracker_service.dart';
import 'manage_period_screen.dart';
import 'delete_period_dialog.dart';
import 'widget/AppBarTitle.dart';
import 'widget/CalenderDayTile.dart';
import 'widget/CalenderGrid.dart';
import 'widget/CalenderHeader.dart';
import 'widget/CalenderLegendItem.dart';
import 'widget/CustomButton.dart';
import 'widget/EmptyStateWidget.dart';

class PeriodCalendarScreen extends StatefulWidget {
  const PeriodCalendarScreen({super.key, required this.periodService});
  final PeriodService periodService;

  @override
  State<PeriodCalendarScreen> createState() => _PeriodCalendarScreenState();
}

class _PeriodCalendarScreenState extends State<PeriodCalendarScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();

  bool _contains(DateTime date, PeriodEntry period) =>
      !date.isBefore(period.startDate) && !date.isAfter(period.endDate);

  Future<void> _openForm([PeriodEntry? period]) async {
    final isUnusual = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ManagePeriodScreen(
          periodService: widget.periodService,
          period: period,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (isUnusual == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This period is longer than usual. Please check the dates.',
          ),
        ),
      );
    }
  }

  Future<void> _delete(PeriodEntry period) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeletePeriodDialog(period: period),
    );
    if (confirmed == true) {
      widget.periodService.deletePeriod(period.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final periods = widget.periodService.getPeriods();
    PeriodEntry? selectedPeriod;
    for (final period in periods) {
      if (_contains(_selectedDate, period)) {
        selectedPeriod = period;
        break;
      }
    }
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const AppBarTitle(title: 'Period Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
              final periodDay = periods.any((p) => _contains(date, p));
              return CalenderDayTile(
                date: date,
                isToday: DateUtils.isSameDay(date, DateTime.now()),
                isPeriod: periodDay,
                isSelected: DateUtils.isSameDay(date, _selectedDate),
                onTap: () => setState(() => _selectedDate = date),
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              CalenderLegendItem(
                color: colors.secondaryContainer,
                label: 'Logged period',
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (periods.isEmpty)
            EmptyStateWidget(
              title: 'No periods logged yet',
              message: 'Tap a date to begin.',
              icon: Icons.calendar_month_outlined,
              action: CustomButton(
                label: 'Add period',
                icon: Icons.add,
                onPressed: () => _openForm(),
              ),
            ),
          if (periods.isNotEmpty) ...[
            Text(
              'Selected date: ${MaterialLocalizations.of(context).formatMediumDate(_selectedDate)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (selectedPeriod == null)
              CustomButton(
                label: 'Add period',
                icon: Icons.add,
                onPressed: () => _openForm(),
              )
            else
              Card(
                child: ListTile(
                  title: const Text('Logged period'),
                  subtitle: Text(
                    '${MaterialLocalizations.of(context).formatMediumDate(selectedPeriod.startDate)} – ${MaterialLocalizations.of(context).formatMediumDate(selectedPeriod.endDate)}',
                  ),
                  trailing: Wrap(
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _openForm(selectedPeriod!),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(selectedPeriod!),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Previous entries',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...periods.reversed.map(
              (p) => Card(
                child: ListTile(
                  title: Text(
                    '${MaterialLocalizations.of(context).formatMediumDate(p.startDate)} – ${MaterialLocalizations.of(context).formatMediumDate(p.endDate)}',
                  ),
                  subtitle: Text('${p.durationInDays} days'),
                  onTap: () => setState(() {
                    _selectedDate = p.startDate;
                    _month = DateTime(p.startDate.year, p.startDate.month);
                  }),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _openForm(p),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
