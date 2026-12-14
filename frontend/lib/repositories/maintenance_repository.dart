import '../models/maintenance_operation.dart';

abstract interface class MaintenanceRepository {
  Future<MaintenanceOperation> openMaintenance(int id);
  Future<MaintenanceOperation> saveMaintenance(
    int id,
    Map<String, Object> draft,
  );
  Future<List<String>> maintenanceReadiness(int id);
}
