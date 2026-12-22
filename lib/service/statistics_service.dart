import '../model/dailylog.dart';
import '../model/periodCycle.dart';
import '../model/periodEntry.dart';

class StatisticsService {
  StatisticsService([
    List<PeriodCycle> cycles = const [],
    List<PeriodEntry> periods = const [],
  ]) : _cycles = cycles,
       _periods = periods;

  final List<PeriodCycle> _cycles;
  final List<PeriodEntry> _periods;

  bool hasEnoughData() {
    return _cycles.where((cycle) => cycle.isComplete()).length >= 2;
  }

  double? calculateAverageCycleLength() {
    if (!hasEnoughData()) return null;

    final lengths = _cycles
        .where((cycle) => cycle.length != null)
        .map((cycle) => cycle.length!)
        .toList();

    final total = lengths.fold<int>(0, (sum, length) => sum + length);
    return total / lengths.length;
  }

  double? calculateAveragePeriodDuration() {
    if (!hasEnoughData() || _periods.isEmpty) return null;

    final total = _periods.fold<int>(
      0,
      (sum, period) => sum + period.durationInDays,
    );
    return total / _periods.length;
  }

  double averagePeriodLength(List<PeriodEntry> periods) {
    if (periods.isEmpty) return 0;
    return periods.fold<int>(0, (sum, period) => sum + period.durationInDays) /
        periods.length;
  }

  int longestPeriod(List<PeriodEntry> periods) {
    if (periods.isEmpty) return 0;
    return periods
        .map((period) => period.durationInDays)
        .reduce((a, b) => a > b ? a : b);
  }

  int shortestPeriod(List<PeriodEntry> periods) {
    if (periods.isEmpty) return 0;
    return periods
        .map((period) => period.durationInDays)
        .reduce((a, b) => a < b ? a : b);
  }

  Map<String, int> symptomFrequency(List<DailyLog> logs) {
    final result = <String, int>{};
    for (final log in logs) {
      for (final symptom in log.symptoms) {
        result[symptom] = (result[symptom] ?? 0) + 1;
      }
    }
    return result;
  }

  Map<String, int> moodFrequency(List<DailyLog> logs) {
    final result = <String, int>{};
    for (final log in logs) {
      for (final mood in log.moods) {
        result[mood] = (result[mood] ?? 0) + 1;
      }
    }
    return result;
  }
}
