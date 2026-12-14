import '../models/fault_service_operation.dart';

abstract interface class FaultServiceRepository {
  Future<FaultServiceOperation> openFaultService(int id);
  Future<FaultServiceOperation> saveFaultService(
    int id,
    Map<String, Object?> draft,
  );
  Future<List<String>> faultServiceReadiness(int id);
}
