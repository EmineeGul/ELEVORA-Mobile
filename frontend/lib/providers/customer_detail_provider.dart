import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../models/customer_detail.dart';
import '../repositories/task_detail_repository.dart';
import '../repositories/attachment_repository.dart';
import 'approval_history_provider.dart';
import '../repositories/task_repository.dart';

class CustomerDetailProvider extends ChangeNotifier {
  CustomerDetailProvider(
    this._repository,
    this.customerId, {
    TaskDetailRepository? resources,
    int? initialElevatorId,
  }) : _resources = resources is MobileTaskDetailRepository ? resources : null {
    _pendingElevator = initialElevatorId;
    final repo = _resources;
    if (repo != null) {
      reports = ApprovalHistoryProvider(repo.approvals)
        ..addListener(_reportChanged);
    }
  }

  final MobileTaskDetailRepository? _resources;
  ApprovalHistoryProvider? reports;

  void _reportChanged() {
    if (reports?.expired == true) failure = AuthFailure.invalidCredentials;
    if (!_disposed) notifyListeners();
  }

  AttachmentRepository? attachments(ArchiveFile file) {
    if (selectedElevator?.archive?.files.contains(file) != true) return null;
    return _resources?.attachments(file.taskId);
  }

  final TaskRepository _repository;
  final int customerId;
  CustomerDetail? detail;
  AuthFailure? failure;
  bool loading = false;
  bool _disposed = false;
  final _elevators = <int, CustomerElevator>{};
  int? _buildingId;
  int? _elevatorId;
  int? _pendingElevator;

  int? get buildingId => _buildingId;
  CustomerElevator? get selectedElevator => _elevators[_elevatorId];
  Set<int> get buildingIds => {
    for (final elevator in _elevators.values) ?elevator.buildingId,
  };
  List<int> get elevatorIds => [
    for (final elevator in _elevators.values)
      if (_buildingId == null || elevator.buildingId == _buildingId)
        elevator.elevatorId,
  ];

  void _syncSelection() {
    if (!buildingIds.contains(_buildingId)) _buildingId = null;
    final ids = elevatorIds;
    if (!ids.contains(_elevatorId)) {
      _elevatorId = ids.isEmpty ? null : ids.first;
    }
  }

  void selectBuilding(int? id) {
    if (id != null && !buildingIds.contains(id)) return;
    _buildingId = id;
    _syncSelection();
    notifyListeners();
  }

  void selectElevator(int? id) {
    if (id == null || !elevatorIds.contains(id)) return;
    _elevatorId = id;
    notifyListeners();
  }

  Future<void> load() async {
    if (loading || _disposed) return;
    loading = true;
    failure = null;
    notifyListeners();
    try {
      final result = await (_repository as CustomerRepository).customerDetail(
        customerId,
      );
      if (_disposed) return;
      if (result != null && result.customer.customerId != customerId) {
        throw AuthFailure.unexpected;
      }
      detail = result;
      _elevators.clear();
      for (final elevator in result?.elevators ?? const <CustomerElevator>[]) {
        _elevators[elevator.elevatorId] = elevator;
      }
      if (_pendingElevator != null) {
        final target = _elevators[_pendingElevator];
        if (target == null) throw AuthFailure.notFound;
        _buildingId = target.buildingId;
        _elevatorId = target.elevatorId;
        _pendingElevator = null;
      }
      _syncSelection();
    } catch (error) {
      if (_disposed) return;
      detail = null;
      _elevators.clear();
      _syncSelection();
      failure = error is AuthFailure ? error : AuthFailure.unexpected;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    reports?.dispose();
    super.dispose();
  }
}
