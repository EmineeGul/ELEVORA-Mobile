class CalendarTask {
  CalendarTask.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int,
        number = json['number'] as String,
        type = json['type'] as String,
        status = json['status'] as String,
        priority = json['priority'] as String?,
        scheduled = json['scheduled'] as String,
        scheduledEnd = json['scheduledEnd'] as String?,
        deadline = json['deadline'] as String?,
        title = json['title'] as String?,
        customerName = (json['names'] as Map?)?['customerName'] as String?,
        elevatorCode = (json['names'] as Map?)?['elevatorCode'] as String?,
        customerId = json['customerId'] as int?,
        elevatorId = json['elevatorId'] as int?,
        location = json['location'] as String?;

  final String? title, customerName, elevatorCode;
  final int id;
  final String number, type, status;
  final String? priority, location;
  final int? customerId, elevatorId;

  // The API supplies organization-local wall times without a UTC offset.
  final String scheduled;
  final String? scheduledEnd, deadline;

  String get scheduledDay => scheduled.split('T').first;

  static final _time = RegExp(r'T([01]\d|2[0-3]):[0-5]\d');
  static String? _clock(String? timestamp) =>
      _time.firstMatch(timestamp ?? '')?.group(0)?.substring(1);

  String? get startTime => _clock(scheduled);
  String? get endTime => _clock(scheduledEnd);
}
