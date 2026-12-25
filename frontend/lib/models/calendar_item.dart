class CalendarItem {
  CalendarItem.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int,
        number = json['number'] as String,
        type = json['type'] as String,
        status = json['status'] as String,
        priority = json['priority'] as String?,
        title = json['title'] as String?,
        customerName = (json['names'] as Map?)?['customerName'] as String?,
        elevatorCode = (json['names'] as Map?)?['elevatorCode'] as String?,
        customerId = json['customerId'] as int?,
        elevatorId = json['elevatorId'] as int?,
        scheduled = json['scheduled'] as String?,
        upcoming = json['upcoming'] as bool,
        today = json['today'] as bool,
        thisWeek = json['thisWeek'] as bool,
        urgent = json['urgent'] as bool,
        overdueSeconds = json['overdueSeconds'] as int?;

  final String? title, customerName, elevatorCode;
  final int id;
  final String number, type, status;
  final String? priority, scheduled;
  final int? customerId, elevatorId, overdueSeconds;
  final bool upcoming, urgent, today, thisWeek;
}
