import 'package:flutter/foundation.dart';

import '../models/calendar_task.dart';
import '../models/calendar_stats.dart';
import '../models/calendar_item.dart';
import '../models/task_list.dart';
import '../repositories/task_repository.dart';

enum CalendarGroup { today, week, maintenance, overdue }

class CalendarProvider extends ChangeNotifier {
  CalendarProvider(this._repository);

  final TaskRepository _repository;
  CalendarStats? stats;
  bool statsLoading = false;
  bool statsFailed = false;
  bool _disposed = false;

  List<CalendarItem> upcoming = const [];
  List<CalendarItem> _current = const [];
  List<CalendarItem> group(CalendarGroup group) => switch (group) {
    CalendarGroup.today => _current.where((item) => item.today).toList(),
    CalendarGroup.week => _current.where((item) => item.thisWeek).toList(),
    CalendarGroup.maintenance => upcoming,
    CalendarGroup.overdue => alerts.where((item) => item.overdueSeconds != null).toList(),
  };
  List<CalendarItem> alerts = const [];
  bool itemsLoading = false;
  bool itemsFailed = false;

  Future<void> loadItems() async {
    if (itemsLoading) return;
    itemsLoading = true;
    itemsFailed = false;
    notifyListeners();
    try {
      final items = await (_repository as CalendarRepository).calendarItems();
      if (_disposed) return;
      _current = items;
      upcoming = items.where((item) => item.upcoming).toList();
      alerts = items.where((item) => item.urgent || item.overdueSeconds != null).toList();
    } catch (_) {
      itemsFailed = true;
    } finally {
      itemsLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> loadStats() async {
    if (statsLoading) return;
    statsLoading = true;
    statsFailed = false;
    stats = null;
    notifyListeners();
    try {
      stats = await (_repository as CalendarRepository).calendarStats();
    } catch (_) {
      statsFailed = true;
    } finally {
      statsLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  final _pending = <(DateTime, DateTime), Future<List<CalendarTask>>>{};
  final _tasks = <String, List<CalendarTask>>{};
  (DateTime, DateTime)? _range;
  int _revision = 0;
  bool loading = false;
  bool failed = false;

  Map<String, String> filters = const {};
  Iterable<CalendarTask> get visibleTasks => _tasks.values.expand((day) => day);

  void applyFilters(Map<String, String> values) {
    filters = Map.unmodifiable(values);
    notifyListeners();
  }

  List<CalendarTask> tasksOn(DateTime date) {
    final tasks = _tasks[taskDateParameter(date)] ?? const <CalendarTask>[];
    if (filters.isEmpty) return tasks;
    return tasks.where((task) {
      final type = task.type == 'kontrol' ? 'servis' : task.type;
      return (filters['type'] == null || filters['type'] == type) &&
          (filters['status'] == null || filters['status'] == task.status) &&
          (filters['priority'] == null || filters['priority'] == task.priority) &&
          (filters['customer'] == null || filters['customer'] == task.customerId?.toString()) &&
          (filters['elevator'] == null || filters['elevator'] == task.elevatorId?.toString());
    }).toList();
  }

  List<({CalendarTask first, CalendarTask second, bool sameStart, bool overlap})>
      alertsForRange() {
    // Compare organization wall times without applying the device's DST rules.
    DateTime? time(String? value) => value == null || !value.contains('T')
        ? null
        : DateTime.tryParse('${value}Z');
    final entries = [
      for (final task in visibleTasks)
        if (task.status != 'iptal_edildi' && task.startTime != null)
          (task: task, start: time(task.scheduled), end: time(task.scheduledEnd)),
    ]..sort((a, b) => a.task.scheduled.compareTo(b.task.scheduled));
    final result = <({CalendarTask first, CalendarTask second, bool sameStart, bool overlap})>[];
    for (var i = 0; i < entries.length; i++) {
      final a = entries[i];
      final start = a.start;
      if (start == null) continue;
      final end = a.end;
      for (var j = i + 1; j < entries.length; j++) {
        final b = entries[j];
        final next = b.start;
        if (next == null) continue;
        final sameStart = start == next;
        if (!sameStart && (end == null || !next.isBefore(end))) break;
        final overlap = end != null && end.isAfter(start) &&
            next.isBefore(end) && (b.end?.isAfter(next) ?? false);
        if (sameStart || overlap) {
          result.add((first: a.task, second: b.task, sameStart: sameStart, overlap: overlap));
        }
      }
    }
    return result;
  }

  Set<String> typesOn(DateTime date) =>
      tasksOn(date).map((task) => task.type).toSet();

  Future<void> load(DateTime start, DateTime end, {bool retry = false}) async {
    final range = (start, end);
    if (_range == range && !retry) return;
    _range = range;
    final revision = ++_revision;
    _tasks.clear();
    loading = true;
    failed = false;
    notifyListeners();
    try {
      final repository = _repository as CalendarRepository;
      final tasks = await _pending.putIfAbsent(
        range,
        () => repository.calendar(start, end).whenComplete(() {
          _pending.remove(range);
        }),
      );
      if (revision != _revision) return;
      for (final task in tasks) {
        _tasks.putIfAbsent(task.scheduledDay, () => <CalendarTask>[]).add(task);
      }
      for (final day in _tasks.values) {
        day.sort((a, b) {
          final order = a.scheduled.compareTo(b.scheduled);
          return order == 0 ? a.id.compareTo(b.id) : order;
        });
      }
    } catch (_) {
      if (revision != _revision) return;
      failed = true;
    }
    loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    super.dispose();
  }
}
