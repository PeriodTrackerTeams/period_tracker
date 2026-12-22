
import 'package:flutter/material.dart';
import '../../model/periodEntry.dart';

class DeletePeriodDialog extends StatelessWidget {
  const DeletePeriodDialog({super.key, required this.period});
  final PeriodEntry period;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Delete period?'),
    content: const Text('Are you sure you want to delete this period entry? This action cannot be undone.'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
    ],
  );
}
