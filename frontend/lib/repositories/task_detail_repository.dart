import '../models/task_detail.dart';
import '../core/storage/form_draft.dart';
import '../services/approval_history_api.dart';
import 'approval_repository.dart';
import '../models/service_report.dart';
import 'attachment_repository.dart';
import 'material_repository.dart';
import '../services/task_api.dart';
import 'auth_repository.dart';
import 'fault_service_repository.dart';
import '../models/fault_service_operation.dart';
import 'maintenance_repository.dart';
import '../models/maintenance_operation.dart';

abstract interface class TaskDetailRepository {
  Future<TaskDetail> detail(int id);
  Future<TaskDetail> start(int id);
  Future<TaskHistoryPage> history(int id, int page);
}

abstract interface class TaskResources {
  MaterialRepository materials(int task);
  AttachmentRepository attachments(int task);
}

abstract interface class TaskWorkflow {
  Future<TaskDetail> transition(int id, String action, {int? version});
}

abstract interface class ReportRepository {
  Future<ServiceReport> report(
    int id, {
    Map<String, Object>? draft,
    bool preview = false,
  });
  Future<TaskDetail> submitReport(int id, Map<String, Object> version);
}

abstract interface class DeliveryRepository implements ReportRepository {
  Future<ReportMap> delivery(int id, {String path, Map<String, Object>? body});
}

class MobileTaskDetailRepository
    implements
        FormDraftRepository,
        DeliveryRepository,
        TaskWorkflow,
        TaskResources,
        TaskDetailRepository,
        MaintenanceRepository,
        FaultServiceRepository {
  const MobileTaskDetailRepository(
    this._api,
    this._auth, {
    this.adminFieldOperations = false,
  });
  @override
  Future<TaskDetail> transition(int id, String action, {int? version}) => _auth
      .authorized((bearer) => _api.transition(bearer, id, action, version));

  ApprovalRepository get approvals => MobileApprovals(
    ApprovalHistoryApi(_api.client),
    _auth,
    transition,
    detail,
  );

  final bool adminFieldOperations;
  final TaskApi _api;
  @override
  Future<ReportMap> delivery(
    int id, {
    String path = '',
    Map<String, Object>? body,
  }) => _auth.authorized((token) => _api.delivery(token, id, path, body));
  @override
  Future<ServiceReport> report(
    int id, {
    Map<String, Object>? draft,
    bool preview = false,
  }) => _auth.authorized(
    (token) => _api.report(token, id, draft: draft, preview: preview),
  );
  @override
  Future<TaskDetail> submitReport(int id, Map<String, Object> version) =>
      _auth.authorized((token) => _api.submitReport(token, id, version));
  final MobileAuthRepository _auth;
  @override
  FormDraft? localDraft(int taskId, String kind) => _auth.localDraft(taskId, kind);
  @override
  MaterialRepository materials(int task) =>
      MobileMaterials(_api.client, _auth, task);
  @override
  AttachmentRepository attachments(int task) =>
      TaskAttachments(_api.attachments, _auth, task);

  @override
  Future<MaintenanceOperation> openMaintenance(int id) =>
      _auth.authorized((bearer) => _api.maintenance(bearer, id));

  @override
  Future<MaintenanceOperation> saveMaintenance(
    int id,
    Map<String, Object> draft,
  ) => _auth.authorized((bearer) => _api.maintenance(bearer, id, draft: draft));

  @override
  Future<List<String>> maintenanceReadiness(int id) =>
      _auth.authorized((bearer) => _api.maintenanceReadiness(bearer, id));

  @override
  Future<FaultServiceOperation> openFaultService(int id) =>
      _auth.authorized((bearer) => _api.faultService(bearer, id));

  @override
  Future<FaultServiceOperation> saveFaultService(
    int id,
    Map<String, Object?> draft,
  ) =>
      _auth.authorized((bearer) => _api.faultService(bearer, id, draft: draft));

  @override
  Future<List<String>> faultServiceReadiness(int id) =>
      _auth.authorized((bearer) => _api.faultServiceReadiness(bearer, id));

  @override
  Future<TaskDetail> detail(int id) => _auth.authorized(
    (bearer) =>
        _api.detail(bearer, id, adminFieldOperations: adminFieldOperations),
  );

  @override
  Future<TaskDetail> start(int id) => _auth.authorized(
    (bearer) =>
        _api.start(bearer, id, adminFieldOperations: adminFieldOperations),
  );

  @override
  Future<TaskHistoryPage> history(int id, int page) => _auth.authorized(
    (bearer) => _api.history(
      bearer,
      id,
      page,
      adminFieldOperations: adminFieldOperations,
    ),
  );
}
