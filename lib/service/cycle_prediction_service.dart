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
    if (_cycles.isEmpty) return null;

    final average = _statistics.calculateAverageCycleLength();
    final latestStart = _cycles.last.startDate;

    if (latestStart == null || average == null) return null;
    return _dateOnly(latestStart).add(Duration(days: average.round()));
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
    int? shortest;
    int? longest;
    int count = 0;

    for (final cycle in _cycles) {
      final length = cycle.length;
      if (length == null) continue;

      count++;
      if (shortest == null || length < shortest) shortest = length;
      if (longest == null || length > longest) longest = length;
    }

    return count >= 2 && longest! - shortest! > 7;
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
