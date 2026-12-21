import 'package:flutter_test/flutter_test.dart';

import 'package:period_tracker/model/dailyLog.dart';
import 'package:period_tracker/service/dailyLog_service.dart';

void main() {
  final today = DateTime(2026, 12, 19);

  group('DailyLogService', () {
    late DailyLogService service;

    setUp(() {
      service = DailyLogService(now: () => today);
    });

    // 4 correct test cases
    
    //correct test case 1
    test('saves and retrieves a daily log', () {
      final result = service.saveLog(
        DateTime(2026, 12, 18, 14, 30),
        symptoms: ['cramps', 'headache'],
        moods: ['calm'],
      );

      expect(result, isNull);
      final log = service.getLog(DateTime(2026, 12, 18));
      expect(log, isNotNull);
      expect(log!.symptoms, ['cramps', 'headache']);
      expect(log.moods, ['calm']);
    });

// correct test case 2
    test('updates an existing log for the same calendar date', () {
      service.saveLog(DateTime(2026, 12, 18), symptoms: ['cramps']);
      service.saveLog(DateTime(2026, 12, 18, 20), symptoms: ['fatigue'], moods: ['happy']);

      expect(service.getAllLogs(), hasLength(1));
      expect(service.getLog(DateTime(2026, 12, 18))!.symptoms, ['fatigue']);
    });

    // correct test case 3
    test('returns logs newest first', () {
      service.saveLog(DateTime(2026, 12, 16));
      service.saveLog(DateTime(2026, 12, 18));
      service.saveLog(DateTime(2026, 12, 17));

      expect(
        service.getAllLogs().map((log) => log.date.day).toList(),
        [18, 17, 16],
      );
    });

    // correct test case 4
    test('deletes a log by date', () {
      service.saveLog(DateTime(2026, 12, 18));

      service.deleteLog(DateTime(2026, 12, 18));

      expect(service.getLog(DateTime(2026, 12, 18)), isNull);
    });

    // 1 edge case
    test('accepts a log dated today even when the time is later', () {
      final result = service.saveLog(DateTime(2026, 12, 19, 23, 59));

      expect(result, isNull);
      expect(service.getLog(today), isNotNull);
    });

    // incorrect-input test case 1
    test('rejects a log dated in the future', () {
      final result = service.saveLog(DateTime(2026, 12, 20));

      expect(result, 'Dates cannot be in the future');
      expect(service.getAllLogs(), isEmpty);
    });
  });
}

