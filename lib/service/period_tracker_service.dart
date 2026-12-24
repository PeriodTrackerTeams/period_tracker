import '../model/periodCycle.dart';
import '../model/periodEntry.dart';

class PeriodService {
  PeriodService({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final List<PeriodEntry> _periods = [];

  String? addPeriod(DateTime startDate, DateTime endDate) {
    final error = _checkDates(startDate, endDate);
    if (error != null) return error;

    _periods.add(
      PeriodEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        startDate: _dateOnly(startDate),
        endDate: _dateOnly(endDate),
      ),
    );
    return null;
  }

  String? editPeriod(String id, DateTime startDate, DateTime endDate) {
    final index = _periods.indexWhere((period) => period.id == id);
    if (index == -1) return 'Period not found';

    final error = _checkDates(startDate, endDate, ignoreId: id);
    if (error != null) return error;

    _periods[index].startDate = _dateOnly(startDate);
    _periods[index].endDate = _dateOnly(endDate);
    return null;
  }

  String? _checkDates(
    DateTime startDate,
    DateTime endDate, {
    String? ignoreId,
  }) {
    final cleanStart = _dateOnly(startDate);
    final cleanEnd = _dateOnly(endDate);

    if (cleanEnd.isBefore(cleanStart)) {
      return 'End date cannot be before start date';
    }

    final today = _dateOnly(_now());
    if (cleanStart.isAfter(today) || cleanEnd.isAfter(today)) {
      return 'Dates cannot be in the future';
    }

    for (final period in _periods) {
      if (period.id == ignoreId) continue;
      final startsBeforeExistingEnds = !cleanStart.isAfter(period.endDate);
      final endsAfterExistingStarts = !cleanEnd.isBefore(period.startDate);

      if (startsBeforeExistingEnds && endsAfterExistingStarts) {
        return 'This period overlaps an existing entry';
      }
    }

    return null;
  }

  bool isUnusualDuration(DateTime startDate, DateTime endDate) {
    final duration =
        _dateOnly(endDate).difference(_dateOnly(startDate)).inDays + 1;
    return duration > 15;
  }

  bool deletePeriod(String id) {
    final before = _periods.length;
    _periods.removeWhere((period) => period.id == id);
    return before != _periods.length;
  }

  void add(PeriodEntry period) {
    for (int i = 0; i < _periods.length; i++) {
      if (_periods[i].id == period.id) {
        return;
      }
    }
    _periods.add(period);
  }

  bool update(PeriodEntry period) {
    for (int i = 0; i < _periods.length; i++) {
      if (_periods[i].id == period.id) {
        _periods[i] = period;
        return true;
      }
    }
    return false;
  }

  bool delete(String id) {
    final before = _periods.length;
    deletePeriod(id);
    return before != _periods.length;
  }

  PeriodEntry? getPeriod(String id) => getPeriodById(id);

  PeriodEntry? getLatestPeriod() {
    final periods = getPeriods();
    return periods.isEmpty ? null : periods.last;
  }

  List<PeriodEntry> getPeriods() {
    final result = List<PeriodEntry>.from(_periods);
    result.sort((a, b) => a.startDate.compareTo(b.startDate));
    return result;
  }

  PeriodEntry? getPeriodById(String id) {
    for (final period in _periods) {
      if (period.id == id) {
        return period;
      }
    }
    return null;
  }

  // This is the only service that calculates cycle lengths.
  List<PeriodCycle> getCycles() {
    final periods = getPeriods();
    final cycles = <PeriodCycle>[];

    for (var i = 0; i < periods.length; i++) {
      final current = periods[i];

      if (i < periods.length - 1) {
        final next = periods[i + 1];
        final length = next.startDate.difference(current.startDate).inDays;
        cycles.add(
          PeriodCycle(
            id: 'cycle_${current.id}',
            periodId: current.id,
            startDate: current.startDate,
            endDate: next.startDate.subtract(const Duration(days: 1)),
            length: length,
          ),
        );
      } else {
        cycles.add(
          PeriodCycle(
            id: 'cycle_${current.id}',
            periodId: current.id,
            startDate: current.startDate,
          ),
        );
      }
    }
    return cycles;
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

typedef PeriodTrackerService = PeriodService;
