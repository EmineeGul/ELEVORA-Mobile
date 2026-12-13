import 'dashboard_summary.dart';

const taskStatuses = {
  'pending': 'Bekleyen',
  'inProgress': 'Devam Eden',
  'approval': 'Onay Bekleyen',
  'completed': 'Tamamlanan',
  'correction': 'Düzeltme Bekliyor',
  'cancelled': 'İptal Edildi',
  'dashboardPending': 'Ana sayfa • Bekleyen',
};

const quickTaskStatuses = [
  'all',
  'pending',
  'inProgress',
  'approval',
  'completed',
];
const taskDateRanges = {
  'today': 'Bugün',
  'week': 'Bu Hafta',
  'month': 'Bu Ay',
  'custom': 'Özel Tarih Aralığı',
};
const taskSorts = {
  'priority': 'Önceliğe Göre',
  'scheduled': 'En Yakın Planlanan Tarih',
};

String taskDateParameter(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

class TaskFilters {
  const TaskFilters([this.values = const {}]);

  final Map<String, String> values;

  TaskFilters change(String key, String? value) {
    final next = Map<String, String>.of(values);
    if (value == null || value.isEmpty) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    if (key == 'range') {
      next.remove('dashboardToday');
      if (value != 'custom') {
        next.remove('dateFrom');
        next.remove('dateTo');
      }
    }
    return TaskFilters(Map.unmodifiable(next));
  }

  Map<String, String> get query => {
    for (final entry in values.entries)
      if (!(entry.key == 'range' && entry.value == 'custom'))
        entry.key: entry.value,
  };
}

class TaskListItem {
  TaskListItem.fromJson(Map<String, dynamic> json)
    : task = DashboardTask.fromJson(json),
      overdue = json['overdue'] as bool,
      approval = json['approval'] as String?,
      completedAt = DateTime.tryParse(json['completedAt'] as String? ?? ''),
      deadline = DateTime.tryParse(json['deadline'] as String? ?? ''),
      answered = (json['progress'] as Map?)?['answered'] as int?,
      checklistTotal = (json['progress'] as Map?)?['total'] as int?;

  final DashboardTask task;
  final bool overdue;
  final String? approval;
  final DateTime? completedAt;
  final DateTime? deadline;
  final int? answered;
  final int? checklistTotal;
}

class TaskPage {
  TaskPage.fromJson(Object? value) : this._(value as Map<String, dynamic>);

  TaskPage._(Map<String, dynamic> json)
    : items = (json['items'] as List)
          .map((item) => TaskListItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      total = json['total'] as int,
      page = json['page'] as int,
      hasNext = json['hasNext'] as bool,
      counts = Map<String, int>.from(json['counts'] as Map),
      unread = json['unread'] as int,
      companyDate = DateTime.parse(json['companyDate'] as String);

  final List<TaskListItem> items;
  final int total;
  final int page;
  final bool hasNext;
  final Map<String, int> counts;
  final int unread;
  final DateTime companyDate;
}
