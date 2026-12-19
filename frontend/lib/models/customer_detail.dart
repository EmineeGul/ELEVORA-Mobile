import 'customer_summary.dart';

class CustomerDetail {
  CustomerDetail.fromJson(Map<String, dynamic> json)
      : customer = CustomerSummary.fromJson(json['customer'] as Map<String, dynamic>),
        buildingIds = (json['buildingIds'] as List?)?.cast<int>(),
        taskIds = List<int>.from(json['taskIds'] as List),
        lastMaintenanceAt = DateTime.tryParse(json['lastMaintenanceAt'] as String? ?? ''),
        elevators = (json['elevators'] as List)
            .map((row) => CustomerElevator.fromJson(row as Map<String, dynamic>))
            .toList(growable: false);

  final CustomerSummary customer;
  final List<int>? buildingIds;
  final List<int> taskIds;
  final DateTime? lastMaintenanceAt;
  final List<CustomerElevator> elevators;
}

class CustomerElevator {
  CustomerElevator.fromJson(Map<String, dynamic> json)
      : elevatorId = json['elevatorId'] as int,
        buildingId = json['buildingId'] as int?,
        archive = json['archive'] == null
            ? null
            : ElevatorArchive.fromJson(json['archive'] as Map<String, dynamic>),
        activeTasks = (json['activeTasks'] as List?)
            ?.map((row) => ElevatorTask.fromJson(row as Map<String, dynamic>))
            .toList(growable: false),
        activeTaskCount = json['activeTaskCount'] as int?,
        openFaultCount = json['openFaultCount'] as int?,
        lastMaintenanceAt = DateTime.tryParse(json['lastMaintenanceAt'] as String? ?? ''),
        nextMaintenanceAt = DateTime.tryParse(json['nextMaintenanceAt'] as String? ?? ''),
        taskIds = List<int>.from(json['taskIds'] as List);

  final int elevatorId;
  final ElevatorArchive? archive;
  final List<ElevatorTask>? activeTasks;
  final int? buildingId, activeTaskCount, openFaultCount;
  final DateTime? lastMaintenanceAt, nextMaintenanceAt;
  final List<int> taskIds;
}

typedef ArchiveReport = ({
  int taskId, int submission, String number, DateTime? savedAt, String decision,
});
typedef ArchiveFile = ({
  int taskId, String id, String name, String mime, DateTime? created,
});

class ElevatorArchive {
  ElevatorArchive.fromJson(Map<String, dynamic> json) {
    Iterable<Map<String, dynamic>> rows(String key) =>
        (json[key] as List).cast<Map<String, dynamic>>();
    DateTime? date(dynamic value) => DateTime.tryParse(value as String? ?? '');
    operations = [
      for (final row in rows('operations'))
        (taskId: row['taskId'] as int, number: row['number'] as String,
         type: row['type'] as String, completedAt: date(row['completedAt']),
         assessment: row['assessment'] as String?),
    ];
    parts = [
      for (final row in rows('parts'))
        (taskId: row['taskId'] as int, number: row['number'] as String,
         name: row['name'] as String, quantity: row['quantity'] as String,
         unit: row['unit'] as String, recordedAt: date(row['recordedAt']),
         oldSerial: row['oldSerial'] as String?,
         serials: List<String>.from(row['serials'] as List)),
    ];
    reports = [
      for (final row in rows('reports'))
        (taskId: row['taskId'] as int, submission: row['submission'] as int,
         number: row['number'] as String, savedAt: date(row['savedAt']),
         decision: row['decision'] as String),
    ];
    files = [
      for (final row in rows('files'))
        (taskId: row['taskId'] as int, id: row['id'] as String,
         name: row['name'] as String, mime: row['mime'] as String,
         created: date(row['created'])),
    ];
  }

  late final List<({int taskId, String number, String type,
      DateTime? completedAt, String? assessment})> operations;
  late final List<({int taskId, String number, String name, String quantity,
      String unit, DateTime? recordedAt, String? oldSerial, List<String> serials})> parts;
  late final List<ArchiveReport> reports;
  late final List<ArchiveFile> files;
}

class ElevatorTask {
  ElevatorTask.fromJson(Map<String, dynamic> json)
      : id = json['id'] as int,
        number = json['number'] as String,
        type = json['type'] as String,
        status = json['status'] as String,
        priority = json['priority'] as String?,
        scheduled = DateTime.tryParse(json['scheduled'] as String? ?? ''),
        upcomingMaintenance = json['upcomingMaintenance'] as bool;

  final int id;
  final String number, type, status;
  final String? priority;
  final DateTime? scheduled;
  final bool upcomingMaintenance;
}
