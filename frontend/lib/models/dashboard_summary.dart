class DashboardSummary {
  const DashboardSummary({
    required this.date,
    required this.total,
    required this.pending,
    required this.inProgress,
    required this.completed,
    required this.unread,
    this.latestUnread,
    required this.urgentCount,
    required this.urgent,
    required this.today,
    required this.maintenance,
  });

  factory DashboardSummary.fromJson(Object? raw) {
    final json = raw as Map<String, Object?>;
    List<DashboardTask> tasks(String key) => (json[key] as List)
        .map((entry) => DashboardTask.fromJson(entry as Map<String, Object?>))
        .toList(growable: false);
    return DashboardSummary(
      date: DateTime.parse(json['date'] as String),
      total: json['total'] as int,
      pending: json['pending'] as int,
      inProgress: json['inProgress'] as int,
      completed: json['completed'] as int,
      urgentCount: json['urgentCount'] as int,
      unread: json['unread'] as int,
      latestUnread: json['latestUnread'] as int?,
      urgent: tasks('urgent'),
      today: tasks('today'),
      maintenance: tasks('maintenance'),
    );
  }

  final DateTime date;
  final int? latestUnread;
  final int total, pending, inProgress, completed, unread, urgentCount;
  final List<DashboardTask> urgent, today, maintenance;

  double get progress => total == 0 ? 0 : completed / total;
}

class DashboardTask {
  const DashboardTask(
    this.id,
    this.number,
    this.title,
    this.type,
    this.status,
    this.priority,
    this.description,
    this.customerId,
    this.elevatorId,
    this.scheduled, [
    this.customerName,
    this.elevatorCode,
  ]);

  factory DashboardTask.fromJson(Map<String, Object?> json) => DashboardTask(
    json['id'] as int,
    json['number'] as String,
    json['title'] as String,
    json['type'] as String,
    json['status'] as String,
    json['priority'] as String,
    json['description'] as String?,
    json['customerId'] as int?,
    json['elevatorId'] as int?,
    (json['scheduled'] as String?) == null
        ? null
        : DateTime.parse(json['scheduled'] as String),
    (json['names'] as Map?)?['customerName'] as String?,
    (json['names'] as Map?)?['elevatorCode'] as String?,
  );

  final int id;
  final String number, title, type, status, priority;
  final String? description;
  final int? customerId, elevatorId;
  final String? customerName, elevatorCode;
  final DateTime? scheduled;
}
