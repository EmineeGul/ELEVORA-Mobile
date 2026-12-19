class CustomerSummary {
  CustomerSummary.fromJson(Map<String, dynamic> json)
      : customerId = json['customerId'] as int,
        name = (json['name'] as String?)?.trim(),
        code = json['code'] as String?,
        type = json['type'] as String?,
        buildingCount = json['buildingCount'] as int?,
        elevatorCount = json['elevatorCount'] as int?,
        totalElevatorCount = json['totalElevatorCount'] as int?,
        activeTaskCount = json['activeTaskCount'] as int?,
        openFaultCount = json['openFaultCount'] as int?,
        contactPerson = json['contactPerson'] as String?,
        phone = json['phone'] as String?,
        email = json['email'] as String?,
        address = json['address'] as String?,
        nextMaintenanceAt = DateTime.tryParse(json['nextMaintenanceAt'] as String? ?? ''),
        lastCompletedAt = DateTime.tryParse(json['lastCompletedAt'] as String? ?? '');

  final int customerId;
  final String? name, code, type, contactPerson, phone, email, address;
  final int? buildingCount, elevatorCount, activeTaskCount, openFaultCount;
  final int? totalElevatorCount;
  final DateTime? nextMaintenanceAt, lastCompletedAt;

  String get displayName => name?.isNotEmpty == true ? name! : 'Müşteri #$customerId';
}
