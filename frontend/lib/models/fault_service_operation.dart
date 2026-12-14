import 'maintenance_operation.dart';

class FaultServiceOperation extends MaintenanceOperation {
  FaultServiceOperation.fromJson(Map<String, dynamic> super.json)
    : report = Map<String, dynamic>.from(json['report'] as Map),
      super.fromJson();

  final Map<String, dynamic> report;
  bool get service => task.item.task.type == 'kontrol';
}
