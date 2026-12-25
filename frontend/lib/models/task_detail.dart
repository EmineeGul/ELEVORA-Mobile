import 'task_list.dart';

DateTime? _date(Object? value) => DateTime.tryParse(value as String? ?? '');

enum TaskAction {
  start('START', 'Görevi Başlat'),
  resume('CONTINUE', 'Göreve Devam Et'),
  intervention('CONTINUE_INTERVENTION', 'Müdahaleye Devam Et'),
  report('REPORT', 'Gönderilen Raporu Görüntüle'),
  correct('CORRECT', 'Düzeltmeleri Yap'),
  completed('COMPLETED', 'Tamamlanan İşlemi Görüntüle'),
  records('RECORDS', 'İşlem Kayıtlarını Görüntüle'),
  none('NONE', '');

  const TaskAction(this.code, this.label);
  final String code;
  final String label;
}

class TaskRelations {
  TaskRelations(Map<String, dynamic>? json)
    : customerName = json?['customerName'] as String?,
      customerPhone = json?['customerPhone'] as String?,
      customerAddress = json?['customerAddress'] as String?,
      buildingId = json?['buildingId'] as int?,
      buildingName = json?['buildingName'] as String?,
      elevatorCode = json?['elevatorCode'] as String?,
      brand = json?['brand'] as String?,
      model = json?['model'] as String?,
      elevatorLocationAddress = json?['elevatorLocationAddress'] as String?;

  final String? customerName, customerPhone, customerAddress;
  final int? buildingId;
  final String? buildingName, elevatorCode, brand, model, elevatorLocationAddress;
}

class TaskDetail {
  TaskDetail.fromJson(Object? json) : this._(json as Map<String, dynamic>);

  TaskDetail._(Map<String, dynamic> json)
    : item = TaskListItem.fromJson(json['task'] as Map<String, dynamic>),
      maintenancePlanId = json['maintenancePlanId'] as int?,
      relations = TaskRelations(json['relations'] as Map<String, dynamic>?),
      milliseconds = (json['workTime'] as Map?)?['milliseconds'] as int? ?? 0,
      running = (json['workTime'] as Map?)?['running'] == true,
      paused = (json['workTime'] as Map?)?['paused'] == true,
      technician = json['technician'] as String?,
      planning = TaskPlanning.fromJson(
        json['planning'] as Map<String, dynamic>,
      ),
      correction = json['correction'] as String?,
      checklist = List<String>.from(json['checklist'] as List),
      photos = (json['photos'] as List? ?? const [])
          .map((photo) => TaskPhoto.fromJson(photo as Map<String, dynamic>))
          .toList(),
      history = TaskHistoryPage.fromJson(json['history']),
      unread = json['unread'] as int,
      action = TaskAction.values.firstWhere(
        (value) => value.code == json['action'],
        orElse: () => TaskAction.none,
      );

  final int milliseconds;
  final bool running, paused;
  final TaskListItem item;
  final int? maintenancePlanId;
  final TaskRelations relations;
  final String? technician;
  final TaskPlanning planning;
  final String? correction;
  final List<String> checklist;
  final List<TaskPhoto> photos;
  final TaskHistoryPage history;
  final TaskAction action;
  final int unread;
}

class TaskPhoto {
  TaskPhoto.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      mimeType = json['mimeType'] as String,
      bytes = json['bytes'] as int;

  final String name;
  final String mimeType;
  final int bytes;
}

class TaskPlanning {
  TaskPlanning.fromJson(Map<String, dynamic> json)
    : createdAt = _date(json['createdAt']),
      startedAt = _date(json['startedAt']),
      acceptanceVersion = json['acceptanceVersion'] as int?,
      acceptedAt = _date(json['acceptedAt']);

  final DateTime? createdAt;
  final DateTime? startedAt;
  final int? acceptanceVersion;
  final DateTime? acceptedAt;
}

class TaskHistoryPage {
  TaskHistoryPage.fromJson(Object? json) : this._(json as Map<String, dynamic>);

  TaskHistoryPage._(Map<String, dynamic> json)
    : items = (json['items'] as List)
          .map((row) => TaskHistory.fromJson(row as Map<String, dynamic>))
          .toList(),
      page = json['page'] as int,
      hasNext = json['hasNext'] as bool;

  final List<TaskHistory> items;
  final int page;
  final bool hasNext;
}

class TaskHistory {
  TaskHistory.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      operation = json['operation'] as String,
      actor = json['actor'] as String?,
      occurredAt = DateTime.parse(json['occurredAt'] as String),
      fromStatus = json['fromStatus'] as String?,
      toStatus = json['toStatus'] as String?,
      description = json['description'] as String?;

  final int id;
  final String operation;
  final String? actor;
  final DateTime occurredAt;
  final String? fromStatus;
  final String? toStatus;
  final String? description;
}
