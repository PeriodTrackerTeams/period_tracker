import 'package:flutter/material.dart';

import '../../model/periodEntry.dart';
import '../../service/period_tracker_service.dart';
import 'widget/AppBackButton.dart';

class ManagePeriodScreen extends StatefulWidget {
  const ManagePeriodScreen({
    super.key,
    required this.periodService,
    this.period,
    this.initialDate,
  });

  final PeriodService periodService;
  final PeriodEntry? period;
  final DateTime? initialDate;

  @override
  State<ManagePeriodScreen> createState() => _ManagePeriodScreenState();
}

class _ManagePeriodScreenState extends State<ManagePeriodScreen> {
  DateTime? startDate;
  DateTime? endDate;
  String? message;

  @override
  void initState() {
    super.initState();
    startDate =
        widget.period?.startDate ??
        widget.initialDate ??
        DateUtils.dateOnly(DateTime.now());
    endDate =
        widget.period?.endDate ??
        widget.initialDate ??
        DateUtils.dateOnly(DateTime.now());
  }

  Future<void> chooseDate(bool isStart) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate! : endDate!,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (selected != null) {
      setState(() {
        if (isStart) {
          startDate = selected;
          if (endDate!.isBefore(startDate!)) endDate = selected;
        } else {
          endDate = selected;
        }
      });
    }
  }

  void savePeriod() {
    String? error;

    if (widget.period == null) {
      error = widget.periodService.addPeriod(startDate!, endDate!);
    } else {
      error = widget.periodService.editPeriod(
        widget.period!.id,
        startDate!,
        endDate!,
      );
    }

    if (error != null) {
      setState(() {
        message = error;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(widget.period == null ? 'Add Period' : 'Edit Period'),
        backgroundColor: const Color(0xFFFFB6C1),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Start date'),
            ElevatedButton(
              onPressed: () => chooseDate(true),
              child: Text(
                '${startDate!.day}/${startDate!.month}/${startDate!.year}',
              ),
            ),
            const SizedBox(height: 20),
            const Text('End date'),
            ElevatedButton(
              onPressed: () => chooseDate(false),
              child: Text('${endDate!.day}/${endDate!.month}/${endDate!.year}'),
            ),
            if (message != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  message!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD6336C),
                foregroundColor: Colors.white,
              ),
              onPressed: savePeriod,
              child: const Text('Save'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
