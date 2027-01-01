import 'customer_detail.dart';

class ElevatorIdentity {
  ElevatorIdentity.fromJson(Map<String, dynamic> data)
      : customerId = data['customerId'] as int,
        elevatorId = data['elevatorId'] as int,
        code = data['elevatorCode'] as String?,
        brand = data['brand'] as String?,
        model = data['model'] as String?,
        serial = data['serial'] as String?,
        capacity = data['capacity'] as String?,
        customer = data['customerName'] as String?,
        address = data['address'] as String?,
        customerAddress = data['customerAddress'] as String?,
        tasks = (data['activeTasks'] as List)
            .cast<Map<String, dynamic>>().map(ElevatorTask.fromJson).toList(),
        history = [
          for (final item in data['maintenanceHistory'] as List)
            (number: item['number'] as String,
             date: DateTime.tryParse(item['completedAt'] as String? ?? '')),
        ];

  final int customerId, elevatorId;
  final String? code, brand, model, serial, capacity, customer, address, customerAddress;
  final List<ElevatorTask> tasks;
  final List<({String number, DateTime? date})> history;

  List<ElevatorTask> get faults => tasks.where((t) => t.type == 'ariza').toList();
  DateTime? get last => history.map((h) => h.date).whereType<DateTime>().firstOrNull;
  DateTime? get next => tasks.where((t) => t.upcomingMaintenance)
      .map((t) => t.scheduled).whereType<DateTime>().firstOrNull;
}
