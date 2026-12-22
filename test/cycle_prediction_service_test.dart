import 'package:flutter_test/flutter_test.dart';

import 'package:period_tracker/model/periodCycle.dart';
import 'package:period_tracker/model/periodEntry.dart';
import 'package:period_tracker/service/cycle_prediction_service.dart';
import 'package:period_tracker/service/statistics_service.dart';

void main() {
  group('CyclePredictionService', () {
    // 4 correct test cases

    // correct test case 1
    test('returns no prediction with insufficient complete cycles', () {
      final service = CyclePredictionService([
        PeriodCycle(
          id: 'c1',
          periodId: 'p1',
          startDate: DateTime(2026, 10, 1),
          length: 28,
        ),
      ]);

      expect(service.predictNextPeriod(), isNull);
      expect(service.predictPeriodRange(), isNull);
    });

    // correct test case 2
    test('predicts the next period using the average cycle length', () {
      final service = CyclePredictionService([
        PeriodCycle(
          id: 'c1',
          periodId: 'p1',
          startDate: DateTime(2026, 9, 1),
          length: 28,
        ),
        PeriodCycle(
          id: 'c2',
          periodId: 'p2',
          startDate: DateTime(2026, 9, 29),
          length: 30,
        ),
        PeriodCycle(
          id: 'c3',
          periodId: 'p3',
          startDate: DateTime(2026, 10, 29),
        ),
      ]);

      expect(service.predictNextPeriod(), DateTime(2026, 11, 27));
    });

    // correct test case 3
    test('predicts the period range and fertile window', () {
      final cycles = [
        PeriodCycle(
          id: 'c1',
          periodId: 'p1',
          startDate: DateTime(2026, 9, 1),
          length: 28,
        ),
        PeriodCycle(
          id: 'c2',
          periodId: 'p2',
          startDate: DateTime(2026, 9, 29),
          length: 30,
        ),
        PeriodCycle(
          id: 'c3',
          periodId: 'p3',
          startDate: DateTime(2026, 10, 29),
        ),
      ];
      final periods = [
        PeriodEntry(
          id: 'p1',
          startDate: DateTime(2026, 9, 1),
          endDate: DateTime(2026, 9, 5),
        ),
        PeriodEntry(
          id: 'p2',
          startDate: DateTime(2026, 9, 29),
          endDate: DateTime(2026, 10, 3),
        ),
      ];
      final statistics = StatisticsService(cycles, periods);
      final service = CyclePredictionService(cycles, statistics);

      expect(service.predictPeriodRange(), [
        DateTime(2026, 11, 27),
        DateTime(2026, 12, 1),
      ]);
      expect(service.predictFertileWindow(), [
        DateTime(2026, 11, 8),
        DateTime(2026, 11, 13),
      ]);
    });

    test('does not predict a period range when period records are missing', () {
      final cycles = [
        PeriodCycle(
          id: 'c1',
          periodId: 'p1',
          startDate: DateTime(2026, 9, 1),
          length: 28,
        ),
        PeriodCycle(
          id: 'c2',
          periodId: 'p2',
          startDate: DateTime(2026, 9, 29),
          length: 30,
        ),
        PeriodCycle(
          id: 'c3',
          periodId: 'p3',
          startDate: DateTime(2026, 10, 29),
        ),
      ];
      final service = CyclePredictionService(cycles, StatisticsService(cycles));

      expect(service.predictPeriodRange(), isNull);
    });

    // correct test case 4
    test('detects irregular cycles when the range is greater than 7 days', () {
      final service = CyclePredictionService([
        PeriodCycle(id: 'c1', periodId: 'p1', length: 25),
        PeriodCycle(id: 'c2', periodId: 'p2', length: 34),
      ]);

      expect(service.hasIrregularCycles(), isTrue);
    });

    // 1 edge case
    test('considers a 7-day difference regular', () {
      final service = CyclePredictionService([
        PeriodCycle(id: 'c1', periodId: 'p1', length: 25),
        PeriodCycle(id: 'c2', periodId: 'p2', length: 32),
      ]);

      expect(service.hasIrregularCycles(), isFalse);
    });

    // 1 incorrect / invalid-data case
    test('does not flag irregularity with fewer than two cycle lengths', () {
      final service = CyclePredictionService([
        PeriodCycle(id: 'c1', periodId: 'p1', length: 20),
        PeriodCycle(id: 'c2', periodId: 'p2'),
      ]);

      expect(service.hasIrregularCycles(), isFalse);
    });
  });
}
