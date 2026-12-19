class DailyLog {
  final String id;
  final DateTime date;
  String? cycleId;
  List<String> symptoms;
  List<String> moods;

  DailyLog({
    required this.id,
    required this.date,
    this.cycleId,
    List<String> moods = const [],
    List<String> symptoms = const [],
    List<String> moodId = const [],
    List<String> symtomId = const [],
  }) : moods = moods.isNotEmpty ? moods : moodId,
       symptoms = symptoms.isNotEmpty ? symptoms : symtomId;

  List<String> get moodId => moods;
  List<String> get symtomId => symptoms;
}

typedef Dailylog = DailyLog;
