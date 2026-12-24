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
    int completeCycles = 0;
    for (final cycle in _cycles) {
      if (cycle.isComplete()) completeCycles++;
    }
    return completeCycles >= 2;
  }

  double? calculateAverageCycleLength() {
    if (!hasEnoughData()) return null;

    int total = 0;
    int count = 0;
    for (final cycle in _cycles) {
      if (cycle.length == null) continue;
      total += cycle.length!;
      count++;
    }
    return total / count;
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

    int total = 0;
    for (final period in periods) {
      total += period.durationInDays;
    }
    return total / periods.length;
  }

  int longestPeriod(List<PeriodEntry> periods) {
    if (periods.isEmpty) return 0;

    int longest = periods.first.durationInDays;
    for (final period in periods.skip(1)) {
      if (period.durationInDays > longest) {
        longest = period.durationInDays;
      }
    }
    return longest;
  }

  int shortestPeriod(List<PeriodEntry> periods) {
    if (periods.isEmpty) return 0;

    int shortest = periods.first.durationInDays;
    for (final period in periods.skip(1)) {
      if (period.durationInDays < shortest) {
        shortest = period.durationInDays;
      }
    }
    return shortest;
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
