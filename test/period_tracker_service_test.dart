import 'package:flutter_test/flutter_test.dart';

import 'package:period_tracker/model/periodEntry.dart';
import 'package:period_tracker/service/period_tracker_service.dart';

void main() {
  final today = DateTime(2026, 12, 19);

  group('PeriodTrackerService', () {
    late PeriodService service;

    setUp(() {
      service = PeriodService(now: () => today);
    });

    // 5 correct test cases

    // correct test case 1
    test('adds a valid period', () {
      final result = service.addPeriod(DateTime(2026, 12, 1), DateTime(2026, 12, 5));

      expect(result, isNull);
      expect(service.getPeriods(), hasLength(1));
    });

    // correct test case 2
    test('returns periods sorted by start date', () {
      service.add(PeriodEntry(id: 'later', startDate: DateTime(2026, 12, 10), endDate: DateTime(2026, 12, 12)));
      service.add(PeriodEntry(id: 'earlier', startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 4)));

      expect(service.getPeriods().map((p) => p.id).toList(), ['earlier', 'later']);
    });

    // correct test case 3
    test(' gets a period by its ID', () {
      final entry = PeriodEntry(id: 'p1', startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 4));
      service.add(entry);

      expect(service.getPeriodById('p1'), same(entry));
    });

    // correct test case 4
    test(' deletes an existing period', () {
      service.add(PeriodEntry(id: 'p1', startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 4)));

      expect(service.deletePeriod('p1'), isTrue);
      expect(service.getPeriods(), isEmpty);
    });

    // correct test case 5
    test('calculates a cycle length from consecutive periods', () {
      service.add(PeriodEntry(id: 'p1', startDate: DateTime(2026, 11, 1), endDate: DateTime(2026, 11, 5)));
      service.add(PeriodEntry(id: 'p2', startDate: DateTime(2026, 11, 29), endDate: DateTime(2026, 12, 3)));

      final cycles = service.getCycles();
      expect(cycles.first.length, 28);
      expect(cycles.last.length, isNull);
    });

    // 1 edge case
    test('treats a one-day period as valid', () {
      final result = service.addPeriod(DateTime(2026, 12, 10), DateTime(2026, 12, 10));

      expect(result, isNull);
      expect(service.getLatestPeriod()!.durationInDays, 1);
    });

    // 3 incorrect-input test cases
    // incorrect test case 1
    test(' rejects an end date before the start date', () {
      final result = service.addPeriod(DateTime(2026, 12, 10), DateTime(2026, 12, 9));

      expect(result, 'End date cannot be before start date');
      expect(service.getPeriods(), isEmpty);
    });

    // incorrect test case 2
    test('rejects a period with a future start date', () {
      final result = service.addPeriod(DateTime(2026, 12, 20), DateTime(2026, 12, 21));

      expect(result, 'Dates cannot be in the future');
    });

    // incorrect test case 3
    test('rejects overlapping period dates', () {
      service.add(PeriodEntry(id: 'existing', startDate: DateTime(2026, 12, 1), endDate: DateTime(2026, 12, 5)));

      final result = service.addPeriod(DateTime(2026, 12, 5), DateTime(2026, 12, 8));

      expect(result, 'This period overlaps an existing entry');
      expect(service.getPeriods(), hasLength(1));
    });
  });
}

