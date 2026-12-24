import '../model/dailylog.dart';
import 'period_tracker_service.dart';

class DailyLogService {
  DailyLogService({
    PeriodTrackerService? periodService,
    DateTime Function()? now,
  }) : _periodService = periodService,
       _now = now ?? DateTime.now;

  final PeriodTrackerService? _periodService;
  final DateTime Function() _now;
  final List<DailyLog> _logs = [];

  String? saveLog(
    DateTime date, {
    List<String> symptoms = const [],
    List<String> moods = const [],
  }) {
    final cleanDate = _dateOnly(date);
    if (cleanDate.isAfter(_dateOnly(_now()))) {
      return 'Dates cannot be in the future';
    }

    final log = DailyLog(
      date: cleanDate,
      symptoms: List<String>.from(symptoms),
      moods: List<String>.from(moods),
      cycleId: _findCycleId(cleanDate),
      id: '',
    );

    for (int i = 0; i < _logs.length; i++) {
      if (_sameDay(_logs[i].date, cleanDate)) {
        _logs[i] = log;
        return null;
      }
    }

    _logs.add(log);
    return null;
  }

  DailyLog? getLog(Object date) {
    _refreshCycleLinks();
    for (final log in _logs) {
      if (date is DateTime && _sameDay(log.date, date)) {
        return log;
      }
      if (date is String && log.id == date) {
        return log;
      }
    }
    return null;
  }

  List<DailyLog> getAllLogs() {
    _refreshCycleLinks();
    final result = List<DailyLog>.from(_logs);
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  List<DailyLog> getLogsForCycle(String cycleId) {
    return getAllLogs().where((log) => log.cycleId == cycleId).toList();
  }

  void deleteLog(Object date) {
    if (date is DateTime) {
      _logs.removeWhere((log) => _sameDay(log.date, date));
    } else if (date is String) {
      _logs.removeWhere((log) => log.id == date);
    }
  }

  void add(DailyLog log) {
    for (int i = 0; i < _logs.length; i++) {
      if (_logs[i].id == log.id) {
        _logs[i] = log;
        return;
      }
    }

    _logs.add(log);
  }

  bool update(DailyLog log) {
    for (int i = 0; i < _logs.length; i++) {
      if (_logs[i].id == log.id) {
        _logs[i] = log;
        return true;
      }
    }
    return false;
  }

  bool delete(String id) {
    final before = _logs.length;
    _logs.removeWhere((log) => log.id == id);
    return before != _logs.length;
  }

  void _refreshCycleLinks() {
    for (final log in _logs) {
      log.cycleId = _findCycleId(log.date);
    }
  }

  String? _findCycleId(DateTime date) {
    if (_periodService == null) return null;

    final cycles = _periodService.getCycles();
    for (final cycle in cycles.reversed) {
      final startDate = cycle.startDate;
      if (startDate == null) continue;

      final afterStart = !date.isBefore(_dateOnly(startDate));
      final beforeEnd =
          cycle.endDate == null || !date.isAfter(_dateOnly(cycle.endDate!));
      final notInFuture = !date.isAfter(_dateOnly(_now()));

      if (afterStart && beforeEnd && notInFuture) return cycle.id;
    }
    return null;
  }

  bool _sameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
