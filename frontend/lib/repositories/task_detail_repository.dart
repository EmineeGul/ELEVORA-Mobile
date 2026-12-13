import '../models/task_detail.dart';
import '../services/task_api.dart';
import 'auth_repository.dart';

abstract interface class TaskDetailRepository {
  Future<TaskDetail> detail(int id);
  Future<TaskDetail> start(int id);
  Future<TaskHistoryPage> history(int id, int page);
}

class MobileTaskDetailRepository implements TaskDetailRepository {
  const MobileTaskDetailRepository(this._api, this._auth);
  final TaskApi _api;
  final MobileAuthRepository _auth;

  @override
  Future<TaskDetail> detail(int id) =>
      _auth.authorized((bearer) => _api.detail(bearer, id));

  @override
  Future<TaskDetail> start(int id) =>
      _auth.authorized((bearer) => _api.start(bearer, id));

  @override
  Future<TaskHistoryPage> history(int id, int page) =>
      _auth.authorized((bearer) => _api.history(bearer, id, page));
}
