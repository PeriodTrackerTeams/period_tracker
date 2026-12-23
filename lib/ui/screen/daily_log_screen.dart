import 'package:flutter/material.dart';

import '../../service/dailyLog_service.dart';

class DailyLogScreen extends StatefulWidget {
  const DailyLogScreen({super.key, required this.dailyLogService});
  final DailyLogService dailyLogService;

  @override
  State<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends State<DailyLogScreen> {
  DateTime selectedDate =
      DateTime.now(); // Initialize selectedDate to the current date
  List<String> symptoms =
      []; // Initialize symptoms list to store selected symptoms
  List<String> moods = []; // Initialize moods list to store selected moods
  String?
  message; // Initialize message to display feedback after saving the log

  final List<String> symptomChoices = [
    'Cramps',
    'Headache',
    'Bloating',
    'Fatigue',
    'Acne',
    'Back pain',
  ];
  final List<String> moodChoices = [
    'Happy',
    'Calm',
    'Sad',
    'Anxious',
    'Irritated',
    'Tired',
  ];

  @override
  void initState() {
    super.initState();
    loadLog();
  }

  void loadLog() {
    final log = widget.dailyLogService.getLog(
      selectedDate,
    ); // Fetch the daily log for the selected date from dailyLog_service.dart
    symptoms = log == null ? [] : List<String>.from(log.symptoms); // If log is null, initialize symptoms to an empty list; otherwise, copy the symptoms from the log
    moods = log == null ? [] : List<String>.from(log.moods); // If log is null, initialize moods to an empty list; otherwise, copy the moods from the log
  }

  void chooseDate() {
    showDatePicker( // Show a date picker dialog to select a date for the daily log
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    ).then((date) { // After the user selects a date, update the selectedDate and reload the log for that date
      if (date != null) {
        setState(() {
          selectedDate = date;
          message = null;
          loadLog();
        });
      }
    });
  }

  void saveLog() {
    // Save the daily log for the selected date using dailyLog_service.dart
    final error = widget.dailyLogService.saveLog(
      selectedDate,
      symptoms: symptoms,
      moods: moods,
    );

    if (error != null) {
      //If error is not null, display the error message; otherwise, display a success message
      setState(() {
        message = error;
      });
    } else {
      setState(() {
        message = 'Daily log saved.';
      });
    }
  }

  Widget makeChoices(List<String> choices, List<String> selected) {
    // Create a widget to display a list of selectable choices (symptoms or moods)
    return Wrap(
      spacing: 8,
      children: [
        for (final choice in choices) // Loop through each choice and create a FilterChip for it
          FilterChip(
            label: Text(choice),
            selected: selected.contains(
              choice,
            ), // Check if the choice is selected
            selectedColor: const Color(0xFFFFB6C1),
            onSelected: (value) {
              setState(() {
                if (value) {
                  selected.add(choice);
                } else {
                  selected.remove(choice);
                }
              });
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Log'),
        backgroundColor: const Color(0xFFFFB6C1),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            // Button to choose a date for the daily log
            onPressed: chooseDate,
            child: Text(
              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Symptoms',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Text('Select all that apply'),
          makeChoices(
            symptomChoices,
            symptoms,
          ), // Display the list of selectable symptoms using makeChoices
          const SizedBox(height: 20),
          const Text(
            'Mood',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Text('Select all that apply'),
          makeChoices(
            moodChoices,
            moods,
          ), // Display the list of selectable moods using makeChoices
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD6336C),
              foregroundColor: Colors.white,
            ), //stylefrom method to set the background and foreground colors of the button
            onPressed: saveLog, // Call the saveLog method to save the daily log for the selected date
            child: const Text('Save log'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                symptoms = [];
                moods = [];
                message = null;
              });
            },
            child: const Text('Clear'),
          ),
          if (message != null) Text(message!),
        ],
      ),
    );
  }
}
