
import 'package:flutter/material.dart';
import '../../model/dailyLog.dart';
import '../../service/dailyLog_service.dart';
import 'widget/AppBarTitle.dart';
import 'widget/CustomButton.dart';
import 'widget/WarningMessageWidget.dart';

class DailyLogScreen extends StatefulWidget {
  const DailyLogScreen({super.key, required this.dailyLogService});
  final DailyLogService dailyLogService;
  @override
  State<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends State<DailyLogScreen> {
  DateTime _date = DateTime.now();
  final Set<String> _symptoms = {};
  final Set<String> _moods = {};
  String? _warning;
  final List<String> _symptomOptions = const ['Cramps', 'Headache', 'Bloating', 'Fatigue', 'Acne', 'Back pain'];
  final List<String> _moodOptions = const ['Happy', 'Calm', 'Sad', 'Anxious', 'Irritated', 'Tired'];

  @override
  void initState() {
    super.initState();
    _loadDateLog();
  }

  void _loadDateLog() {
    final log = widget.dailyLogService.getLog(_date);
    _symptoms..clear()..addAll(log?.symptoms ?? []);
    _moods..clear()..addAll(log?.moods ?? []);
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2000), lastDate: DateTime.now());
    if (date != null) setState(() { _date = date; _warning = null; _loadDateLog(); });
  }

  void _save() {
    final error = widget.dailyLogService.saveLog(_date, symptoms: _symptoms.toList(), moods: _moods.toList());
    if (error != null) { setState(() => _warning = error); return; }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Daily log saved')));
  }

  Widget _options(String heading, List<String> options, Set<String> selected) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [Text(heading, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 4, children: options.map((item) => FilterChip(label: Text(item), selected: selected.contains(item), onSelected: (value) => setState(() { if (value) { selected.add(item); } else { selected.remove(item); } }))).toList()),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const AppBarTitle(title: 'Daily Log')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today), label: Text(MaterialLocalizations.of(context).formatFullDate(_date))),
      const SizedBox(height: 24),
      _options('How are you feeling physically?', _symptomOptions, _symptoms),
      const SizedBox(height: 24),
      _options('How is your mood?', _moodOptions, _moods),
      if (_warning != null) ...[const SizedBox(height: 16), WarningMessageWidget(message: _warning!)],
      const SizedBox(height: 24),
      CustomButton(label: 'Save log', icon: Icons.save_outlined, onPressed: _save),
      TextButton(onPressed: () { setState(() { _symptoms.clear(); _moods.clear(); _warning = null; }); }, child: const Text('Clear selections')),
    ]),
  );
}
