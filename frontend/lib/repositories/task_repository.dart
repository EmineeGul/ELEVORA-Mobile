import '../models/task_list.dart';
import '../services/task_api.dart';
import 'auth_repository.dart';

abstract interface class TaskRepository {
  Future<TaskPage> list(Map<String, String> query);
  Future<List<int>> customers(String search);
}

abstract interface class AdminFieldAssignmentRepository {
  Future<TaskPage> assignedFaultOperations(int page);
}

class MobileTaskRepository
    implements TaskRepository, AdminFieldAssignmentRepository {
  const MobileTaskRepository(this._api, this._auth);
  final TaskApi _api;
  final MobileAuthRepository _auth;

  @override
  Future<TaskPage> list(Map<String, String> query) =>
      _auth.authorized((bearer) => _api.list(bearer, query));

  @override
  Future<TaskPage> assignedFaultOperations(int page) =>
      _auth.authorized((bearer) => _api.assignedFaultOperations(bearer, page));

  @override
  Future<List<int>> customers(String search) =>
      _auth.authorized((bearer) => _api.customers(bearer, search));
}
