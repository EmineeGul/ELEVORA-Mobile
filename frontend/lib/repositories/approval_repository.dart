import '../models/approval_history.dart';
import '../models/service_report.dart';
import '../models/task_detail.dart';
import '../services/approval_history_api.dart';
import 'auth_repository.dart';

abstract interface class ApprovalRepository {
  Future<ApprovalPage> page(Map<String, String> query);
  Future<List<int>> options(String key, String search);
  Future<ReportMap> section(int task, bool timeline, int page);
  Future<ServiceReport> report(int task, int submission);
  Future<bool> download(int task, int submission, String decision);
  Future<TaskDetail> revise(int task, bool started);
}

class MobileApprovals implements ApprovalRepository {
  const MobileApprovals(this.api, this.auth, this.transition, this.detail);
  final ApprovalHistoryApi api;
  final MobileAuthRepository auth;
  final Future<TaskDetail> Function(int, String) transition;
  final Future<TaskDetail> Function(int) detail;

  Future<Object?> _get(String path, [Map<String, String> params = const {}]) =>
      auth.authorized((token) => api.get(token, path, params));
  @override
  Future<ApprovalPage> page(Map<String, String> query) async =>
      ApprovalPage(await _get('history', query) as ReportMap);
  @override
  Future<List<int>> options(String key, String search) async => List<int>.from(
    await _get('history/options', {'field': key, 'search': search}) as List,
  );
  @override
  Future<ReportMap> section(int task, bool timeline, int page) async =>
      await _get('$task/${timeline ? 'history' : 'approval-history'}', {
            'page': '$page',
            if (timeline) 'timeline': 'true',
          })
          as ReportMap;
  @override
  Future<ServiceReport> report(int task, int submission) async =>
      archivedReport(await _get('$task/reports/$submission') as ReportMap);
  @override
  Future<bool> download(int task, int submission, String decision) async {
    final bytes = await auth.authorized(
      (token) => api.pdf(token, task, submission, decision),
    );
    return api.save(bytes, task, submission, decision);
  }

  @override
  Future<TaskDetail> revise(int task, bool started) =>
      started ? detail(task) : transition(task, 'revision/start');
}
