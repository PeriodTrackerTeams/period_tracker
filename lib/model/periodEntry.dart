class PeriodEntry {
  final String id;
  DateTime startDate;
  DateTime endDate;

  PeriodEntry({
    required this.id,
    required this.startDate,
    required this.endDate,
  });

  int get durationInDays {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return end.difference(start).inDays + 1;
  }

  bool get isUnusualDuration => durationInDays > 15;
}

typedef Periodentry = PeriodEntry;
