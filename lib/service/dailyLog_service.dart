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

    final cycleId = _findCycleId(cleanDate);
    final existingIndex = _logs.indexWhere(
      (log) => _sameDay(log.date, cleanDate),
    );

    final newLog = DailyLog(
      date: cleanDate,
      symptoms: List<String>.from(symptoms),
      moods: List<String>.from(moods),
      cycleId: cycleId,
      id: '',
    );

    if (existingIndex == -1) {
      _logs.add(newLog);
    } else {
      _logs[existingIndex] = newLog;
    }
    return null;
  }

  DailyLog? getLog(Object date) {
    _refreshCycleLinks();
    for (final log in _logs) {
      if (date is DateTime && _sameDay(log.date, date)) return log;
      if (date is String && log.id == date) return log;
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
    final index = _logs.indexWhere((item) => item.id == log.id);
    if (index == -1) {
      _logs.add(log);
    } else {
      _logs[index] = log;
    }
  }

  bool update(DailyLog log) {
    final index = _logs.indexWhere((item) => item.id == log.id);
    if (index == -1) return false;
    _logs[index] = log;
    return true;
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
    for (var i = cycles.length - 1; i >= 0; i--) {
      final cycle = cycles[i];
      if (cycle.startDate == null) continue;
      final isAfterStart = !date.isBefore(_dateOnly(cycle.startDate!));
      final endDate = cycle.endDate;
      final isBeforeEnd = endDate == null || !date.isAfter(_dateOnly(endDate));
      final isNotFuture = !date.isAfter(_dateOnly(_now()));

      if (isAfterStart && isBeforeEnd && isNotFuture) return cycle.id;
    }
    return null;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
