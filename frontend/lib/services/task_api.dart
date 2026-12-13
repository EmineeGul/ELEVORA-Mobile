import '../core/network/api_client.dart';
import '../models/task_list.dart';
import '../models/task_detail.dart';

class TaskApi {
  const TaskApi(this._client);
  final ApiClient _client;

  Future<TaskDetail> detail(String bearer, int id) async => TaskDetail.fromJson(
    await _client.send(
      'GET',
      '/api/tasks/$id',
      expectedStatus: 200,
      bearer: bearer,
      maxResponseBytes: 512 * 1024,
    ),
  );

  Future<TaskDetail> start(String bearer, int id) async => TaskDetail.fromJson(
    await _client.send(
      'POST',
      '/api/tasks/$id/start',
      expectedStatus: 200,
      bearer: bearer,
      maxResponseBytes: 512 * 1024,
    ),
  );

  Future<TaskHistoryPage> history(String bearer, int id, int page) async =>
      TaskHistoryPage.fromJson(
        await _client.send(
          'GET',
          '/api/tasks/$id/history',
          queryParameters: {'page': '$page'},
          expectedStatus: 200,
          bearer: bearer,
          maxResponseBytes: 512 * 1024,
        ),
      );

  Future<TaskPage> list(String bearer, Map<String, String> query) async =>
      TaskPage.fromJson(
        await _client.send(
          'GET',
          '/api/tasks',
          queryParameters: query,
          expectedStatus: 200,
          bearer: bearer,
          maxResponseBytes: 128 * 1024,
        ),
      );

  Future<List<int>> customers(String bearer, String search) async =>
      List<int>.from(
        await _client.send(
              'GET',
              '/api/tasks/customers',
              queryParameters: {'search': search},
              expectedStatus: 200,
              bearer: bearer,
            )
            as List,
      );
}
