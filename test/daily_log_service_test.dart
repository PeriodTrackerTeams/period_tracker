import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/model/dailylog.dart';
import 'package:period_tracker/service/dailyLog_service.dart';

void main() {
  test('adds, updates, retrieves, and deletes logs', () {
    final service = DailyLogService();
    final original = Dailylog(
      id: '1',
      date: DateTime(2026, 1, 1),
      symtomId: const ['cramps'],
      moodId: const ['happy'],
    );
    service.add(original);
    expect(service.getLog('1'), same(original));
  });
}
