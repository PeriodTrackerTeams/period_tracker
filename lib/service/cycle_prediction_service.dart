import '../model/periodCycle.dart';
import 'statistics_service.dart';

class CyclePredictionService {
  CyclePredictionService([
    List<PeriodCycle> cycles = const [],
    StatisticsService? statistics,
  ]) : _cycles = cycles,
       _statistics = statistics ?? StatisticsService(cycles);

  final List<PeriodCycle> _cycles;
  final StatisticsService _statistics;

  DateTime? predictNextPeriod() {
    if (!_statistics.hasEnoughData()) return null;

    final latest = _cycles.isEmpty ? null : _cycles.last;
    final average = _statistics.calculateAverageCycleLength();

    if (latest == null || latest.startDate == null || average == null) {
      return null;
    }
    return _dateOnly(latest.startDate!).add(Duration(days: average.round()));
  }

  List<DateTime>? predictPeriodRange() {
    final start = predictNextPeriod();
    final averageDuration = _statistics.calculateAveragePeriodDuration();

    if (start == null || averageDuration == null) return null;
    final end = start.add(Duration(days: averageDuration.round() - 1));
    return [start, end];
  }

  List<DateTime>? predictFertileWindow() {
    final nextPeriod = predictNextPeriod();
    if (nextPeriod == null) return null;

    // Approximation: ovulation is around 14 days before the next period.
    final ovulation = nextPeriod.subtract(const Duration(days: 14));
    return [ovulation.subtract(const Duration(days: 5)), ovulation];
  }

  bool hasIrregularCycles() {
    final lengths = _cycles
        .where((cycle) => cycle.length != null)
        .map((cycle) => cycle.length!)
        .toList();

    if (lengths.length < 2) return false;

    lengths.sort();
    return lengths.last - lengths.first > 7;
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
