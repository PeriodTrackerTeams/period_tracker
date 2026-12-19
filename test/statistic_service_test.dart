import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/model/dailylog.dart';
import 'package:period_tracker/model/periodEntry.dart';
import 'package:period_tracker/service/statistics_service.dart';

void main() {
  test('calculates period and symptom statistics', () {
    final service = StatisticsService();
    final periods = [
      Periodentry(
        id: '1',
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 5),
      ),
      Periodentry(
        id: '2',
        startDate: DateTime(2026, 2, 1),
        endDate: DateTime(2026, 2, 7),
      ),
    ];
    final logs = [
      Dailylog(
        id: '1',
        date: DateTime(2026, 1, 1),
        symtomId: const ['cramps', 'headache'],
      ),
      Dailylog(id: '2', date: DateTime(2026, 1, 2), symtomId: const ['cramps']),
    ];

    expect(service.averagePeriodLength(periods), 6);
    expect(service.longestPeriod(periods), 7);
    expect(service.shortestPeriod(periods), 5);
    expect(service.symptomFrequency(logs)['cramps'], 2);
  });
}
