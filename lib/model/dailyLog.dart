class Dailylog {
  final String id;
  final DateTime date;
  final String? cycleId;
  final List<String> symtomId;
  final List<String> moodId;

  new({required this.id, required this.date,  this.cycleId, this.moodId = const [], this.symtomId = const []});
}
