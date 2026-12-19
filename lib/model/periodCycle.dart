class PeriodCycle {
  String id;
  final String periodId;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? length;

  PeriodCycle({
    required this.id,
    required this.periodId,
    this.length,
    this.startDate,
    this.endDate,
  });

  bool isComplete() {
    return length != null;
  }
}

typedef Periodcycle = PeriodCycle;
