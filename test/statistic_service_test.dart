import 'package:flutter_test/flutter_test.dart';

import 'package:period_tracker/model/dailylog.dart';
import 'package:period_tracker/model/periodCycle.dart';
import 'package:period_tracker/model/periodEntry.dart';
import 'package:period_tracker/service/statistics_service.dart';

void main() {
  group('StatisticsService', () {
    final cycles = [
      PeriodCycle(id: 'c1', periodId: 'p1', length: 28),
      PeriodCycle(id: 'c2', periodId: 'p2', length: 30),
      PeriodCycle(id: 'c3', periodId: 'p3'),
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

    // 4 correct test cases

    // correct test case 1
    test('requires at least two complete cycles', () {
      final service = StatisticsService([
        PeriodCycle(id: 'c1', periodId: 'p1', length: 28),
        PeriodCycle(id: 'c2', periodId: 'p2'),
      ]);

      expect(service.hasEnoughData(), isFalse);
    });

    // correct test case 2
    test('calculates the average cycle length', () {
      final service = StatisticsService(cycles, periods);

      expect(service.calculateAverageCycleLength(), 29);
    });

    // correct test case 3
    test('calculates the average period duration', () {
      final service = StatisticsService(cycles, periods);

      expect(service.calculateAveragePeriodDuration(), 5);
    });

    test(
      'returns no average period duration when there are no period records',
      () {
        final service = StatisticsService(cycles);

        expect(service.calculateAveragePeriodDuration(), isNull);
      },
    );

    // correct test case 4
    test('calculates symptom and mood frequency', () {
      final service = StatisticsService();
      final logs = [
        DailyLog(
          id: 'd1',
          date: DateTime(2026, 12, 1),
          symptoms: ['cramps', 'fatigue'],
          moods: ['calm'],
        ),
        DailyLog(
          id: 'd2',
          date: DateTime(2026, 12, 2),
          symptoms: ['cramps'],
          moods: ['sad', 'calm'],
        ),
      ];

      expect(service.symptomFrequency(logs), {'cramps': 2, 'fatigue': 1});
      expect(service.moodFrequency(logs), {'calm': 2, 'sad': 1});
    });
  });
}
