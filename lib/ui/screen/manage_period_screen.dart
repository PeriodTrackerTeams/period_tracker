import 'package:flutter/material.dart';

import '../../model/periodEntry.dart';
import '../../service/period_tracker_service.dart';
import 'widget/AppBarTitle.dart';
import 'widget/AppBackButton.dart';
import 'widget/CustomButton.dart';
import 'widget/WarningMessageWidget.dart';

class ManagePeriodScreen extends StatefulWidget {
  const ManagePeriodScreen({
    super.key,
    required this.periodService,
    this.period,
  });
  final PeriodService periodService;
  final PeriodEntry? period;

  @override
  State<ManagePeriodScreen> createState() => _ManagePeriodScreenState();
}

class _ManagePeriodScreenState extends State<ManagePeriodScreen> {
  late DateTime _start;
  late DateTime _end;
  String? _warning;

  @override
  void initState() {
    super.initState();
    _start = widget.period?.startDate ?? DateTime.now();
    _end = widget.period?.endDate ?? DateTime.now();
  }

  Future<void> _pickDate(bool start) async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (chosen != null) {
      setState(() {
        if (start) {
          _start = chosen;
          if (_end.isBefore(_start)) _end = chosen;
        } else {
          _end = chosen;
        }
      });
    }
  }

  void _save() {
    final error = widget.period == null
        ? widget.periodService.addPeriod(_start, _end)
        : widget.periodService.editPeriod(widget.period!.id, _start, _end);
    if (error != null) {
      setState(() => _warning = error);
      return;
    }
    Navigator.pop(
      context,
      widget.periodService.isUnusualDuration(_start, _end),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const AppBackButton(),
      title: AppBarTitle(
        title: widget.period == null ? 'Add Period' : 'Edit Period',
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Start date', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _pickDate(true),
          icon: const Icon(Icons.calendar_today),
          label: Text(
            MaterialLocalizations.of(context).formatMediumDate(_start),
          ),
        ),
        const SizedBox(height: 20),
        Text('End date', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _pickDate(false),
          icon: const Icon(Icons.calendar_today),
          label: Text(MaterialLocalizations.of(context).formatMediumDate(_end)),
        ),
        if (_warning != null) ...[
          const SizedBox(height: 16),
          WarningMessageWidget(message: _warning!),
        ],
        const SizedBox(height: 24),
        CustomButton(
          label: 'Save period',
          icon: Icons.save_outlined,
          onPressed: _save,
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    ),
  );
}
