import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/model/periodEntry.dart';
import 'package:period_tracker/service/period_tracker_service.dart';

void main() {
  test('stores and retrieves period entries', () {
    final service = PeriodTrackerService();
    final period = Periodentry(
      id: '1',
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 1, 5),
    );

    service.add(period);
    expect(service.getPeriod('1'), same(period));
    expect(service.getLatestPeriod(), same(period));
    expect(service.deletePeriod('1'), isTrue);
  });
}
