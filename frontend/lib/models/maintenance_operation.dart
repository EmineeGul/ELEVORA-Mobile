import 'task_detail.dart';

class MaintenanceOperation {
  MaintenanceOperation.fromJson(Object? value)
    : this._(value as Map<String, dynamic>);

  MaintenanceOperation._(Map<String, dynamic> json)
    : task = TaskDetail.fromJson(json['task']),
      startedAt = DateTime.tryParse(json['startedAt'] as String? ?? ''),
      savedAt = DateTime.tryParse(json['savedAt'] as String? ?? ''),
      editable = json['editable'] as bool,
      draft = Map<String, dynamic>.from(json['draft'] as Map),
      categories = _rows(
        json['categories'],
      ).map(MaintenanceCategory.fromJson).toList(),
      photos = _rows(json['photos']),
      materials = _rows(json['materials']);

  final TaskDetail task;
  final DateTime? startedAt;
  final DateTime? savedAt;
  final bool editable;
  final Map<String, dynamic> draft;
  final List<MaintenanceCategory> categories;
  final List<Map<String, dynamic>> photos;
  final List<Map<String, dynamic>> materials;
}

List<Map<String, dynamic>> _rows(Object? value) =>
    (value as List).cast<Map<String, dynamic>>();

class MaintenanceCategory {
  MaintenanceCategory.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      title = json['title'] as String,
      items = _rows(json['items']).map(MaintenanceItem.fromJson).toList();

  final int id;
  final String title;
  final List<MaintenanceItem> items;
}

class MaintenanceItem {
  MaintenanceItem.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      title = json['title'] as String,
      description = json['description'] as String?,
      required = json['required'] as bool,
      allowsNotApplicable = json['allowsNotApplicable'] as bool,
      safetyControl = json['safetyControl'] as bool?;

  final int id;
  final String title;
  final String? description;
  final bool required;
  final bool allowsNotApplicable;
  final bool? safetyControl;
}
