class NotificationItem {
  NotificationItem.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int,
        type = json['type'] as String,
        title = json['title'] as String,
        message = json['message'] as String,
        priority = json['priority'] as String?,
        taskId = json['taskId'] as int?,
        taskNumber = json['taskNumber'] as String?,
        taskTitle = json['taskTitle'] as String?,
        customerName = (json['names'] as Map?)?['customerName'] as String?,
        elevatorCode = (json['names'] as Map?)?['elevatorCode'] as String?,
        customerId = json['customerId'] as int?,
        read = json['read'] as bool,
        readAt = json['readAt'] as String?,
        urgent = json['urgent'] as bool?,
        actionRequired = json['actionRequired'] as bool?,
        createdAt = json['createdAt'] as String {
    DateTime.parse(createdAt);
  }

  NotificationItem.withStatus(NotificationItem old, NotificationReadStatus status)
      : id = old.id, type = old.type, title = old.title, message = old.message,
        priority = old.priority, taskId = old.taskId, urgent = old.urgent,
        taskNumber = old.taskNumber, taskTitle = old.taskTitle, customerId = old.customerId,
        customerName = old.customerName, elevatorCode = old.elevatorCode,
        actionRequired = old.actionRequired, createdAt = old.createdAt,
        read = status.read, readAt = status.readAt;

  final String? customerName, elevatorCode;
  final int id;
  final String type, title, message, createdAt;
  final String? priority, readAt;
  final int? taskId, customerId;
  final String? taskNumber, taskTitle;
  final bool read;
  final bool? urgent, actionRequired;

  // Preserve the organization's wall time, including across DST transitions.
  String get date => createdAt.substring(0, 10);
  String get timestamp => '${date.substring(8)}.${date.substring(5, 7)}.'
      '${date.substring(0, 4)} • ${createdAt.substring(11, 16)}';
}

class NotificationReadStatus {
  NotificationReadStatus.fromJson(Map<String, dynamic> json)
      : read = json['read'] as bool,
        readAt = json['readAt'] as String?,
        unread = json['unread'] as int;

  final bool read;
  final String? readAt;
  final int unread;
}

class NotificationPage {
  NotificationPage.fromJson(Map<String, dynamic> json)
      : items = (json['items'] as List).cast<Map<String, dynamic>>()
            .map(NotificationItem.fromJson).toList(),
        counts = Map<String, int?>.from(json['counts'] as Map),
        today = json['today'] as String,
        filteredTotal = json['filteredTotal'] as int,
        page = json['page'] as int,
        hasMore = json['hasMore'] as bool;

  final List<NotificationItem> items;
  final Map<String, int?> counts;
  final String today;
  final int page, filteredTotal;
  final bool hasMore;
}
