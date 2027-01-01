import '../core/network/api_client.dart';
import 'attachment_api.dart';
import '../models/task_list.dart';
import '../models/calendar_task.dart';
import '../models/calendar_stats.dart';
import '../models/calendar_item.dart';
import '../models/customer_summary.dart';
import '../models/customer_detail.dart';
import '../models/elevator_identity.dart';
import '../models/fault_service_operation.dart';
import '../models/maintenance_operation.dart';
import '../models/task_detail.dart';
import '../models/service_report.dart';

class TaskApi {
  const TaskApi(this._client);
  Future<ElevatorIdentity> resolveQr(String bearer, String code) async {
    final data = await _client.send('POST', '/api/elevators/resolve-qr',
        expectedStatus: 200, bearer: bearer, json: {'code': code});
    if (data case {'customerId': int customer, 'elevatorId': int elevator}
        when customer > 0 && elevator > 0) {
      return ElevatorIdentity.fromJson(data as Map<String, dynamic>);
    }
    throw const FormatException();
  }
  final ApiClient _client;
  ApiClient get client => _client;
  AttachmentApi get attachments => AttachmentApi(_client.baseUrl);

  Future<ReportMap> delivery(
    String bearer,
    int id,
    String path,
    Map<String, Object>? body,
  ) async =>
      await _client.send(
            body == null
                ? 'GET'
                : path == '/draft'
                ? 'PUT'
                : 'POST',
            '/api/tasks/$id/delivery$path',
            expectedStatus: 200,
            bearer: bearer,
            json: body,
            maxResponseBytes: 1024 * 1024,
          )
          as ReportMap;

  Future<ServiceReport> report(
    String bearer,
    int id, {
    Map<String, Object>? draft,
    bool preview = false,
  }) async => ServiceReport(
    await _client.send(
          draft == null ? 'GET' : 'PUT',
          '/api/tasks/$id/report${draft != null
              ? '/draft'
              : preview
              ? '/preview'
              : ''}',
          expectedStatus: 200,
          bearer: bearer,
          json: draft,
          maxResponseBytes: 8 * 1024 * 1024,
        )
        as Map<String, dynamic>,
  );

  Future<TaskDetail> submitReport(
    String bearer,
    int id,
    Map<String, Object> version,
  ) async => TaskDetail.fromJson(
    await _client.send(
      'POST',
      '/api/tasks/$id/submit',
      expectedStatus: 200,
      bearer: bearer,
      json: version,
    ),
  );

  Future<TaskDetail> transition(
    String bearer,
    int id,
    String action,
    int? version,
  ) async => TaskDetail.fromJson(
    await _client.send(
      'POST',
      '/api/tasks/$id/$action',
      bearer: bearer,
      expectedStatus: 200,
      json: version == null ? null : {'version': version},
    ),
  );

  Future<MaintenanceOperation> maintenance(
    String bearer,
    int id, {
    Map<String, Object>? draft,
  }) async => MaintenanceOperation.fromJson(
    await _client.send(
      draft == null ? 'POST' : 'PUT',
      '/api/tasks/$id/maintenance${draft == null ? '' : '/draft'}',
      expectedStatus: 200,
      bearer: bearer,
      json: draft,
      maxResponseBytes: 2 * 1024 * 1024,
    ),
  );

  Future<List<String>> maintenanceReadiness(String bearer, int id) async {
    final response =
        await _client.send(
              'GET',
              '/api/tasks/$id/maintenance/readiness',
              expectedStatus: 200,
              bearer: bearer,
            )
            as Map<String, dynamic>;
    return List<String>.from(response['errors'] as List);
  }

  Future<FaultServiceOperation> faultService(
    String bearer,
    int id, {
    Map<String, Object?>? draft,
  }) async => FaultServiceOperation.fromJson(
    await _client.send(
          draft == null ? 'POST' : 'PUT',
          '/api/tasks/$id/fault-service${draft == null ? '' : '/draft'}',
          expectedStatus: 200,
          bearer: bearer,
          json: draft == null
              ? null
              : {
                  for (final entry in draft.entries)
                    if (entry.value case final Object value) entry.key: value,
                },
          maxResponseBytes: 2 * 1024 * 1024,
        )
        as Map<String, dynamic>,
  );

  Future<List<String>> faultServiceReadiness(String bearer, int id) async {
    final value =
        await _client.send(
              'GET',
              '/api/tasks/$id/fault-service/readiness',
              expectedStatus: 200,
              bearer: bearer,
            )
            as Map<String, dynamic>;
    return List<String>.from(value['errors'] as List);
  }

  Future<TaskDetail> detail(
    String bearer,
    int id, {
    bool adminFieldOperations = false,
  }) async => TaskDetail.fromJson(
    await _client.send(
      'GET',
      '${_taskPath(adminFieldOperations)}/$id',
      expectedStatus: 200,
      bearer: bearer,
      maxResponseBytes: 512 * 1024,
    ),
  );

  Future<TaskDetail> start(
    String bearer,
    int id, {
    bool adminFieldOperations = false,
  }) async => TaskDetail.fromJson(
    await _client.send(
      'POST',
      '${_taskPath(adminFieldOperations)}/$id/start',
      expectedStatus: 200,
      bearer: bearer,
      maxResponseBytes: 512 * 1024,
    ),
  );

  Future<TaskHistoryPage> history(
    String bearer,
    int id,
    int page, {
    bool adminFieldOperations = false,
  }) async => TaskHistoryPage.fromJson(
    await _client.send(
      'GET',
      '${_taskPath(adminFieldOperations)}/$id/history',
      queryParameters: {'page': '$page'},
      expectedStatus: 200,
      bearer: bearer,
      maxResponseBytes: 512 * 1024,
    ),
  );

  String _taskPath(bool adminFieldOperations) =>
      adminFieldOperations ? '/api/tasks/field-operations' : '/api/tasks';

  Future<List<CalendarItem>> calendarItems(String bearer) async {
    final response = await _client.send(
      'GET',
      '/api/dashboard/calendar-items',
      expectedStatus: 200,
      bearer: bearer,
      maxResponseBytes: 2 * 1024 * 1024,
    ) as List;
    return response
        .map((item) => CalendarItem.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<CalendarStats> calendarStats(String bearer) async {
    final response = await _client.send(
      'GET',
      '/api/dashboard/calendar-stats',
      expectedStatus: 200,
      bearer: bearer,
    );
    return CalendarStats.fromJson(response as Map<String, dynamic>);
  }

  Future<List<CalendarTask>> calendar(
    String bearer,
    DateTime start,
    DateTime end,
  ) async {
    final response = await _client.send(
      'GET',
      '/api/tasks/calendar',
      queryParameters: {
        'startDate': taskDateParameter(start),
        'endDate': taskDateParameter(end),
      },
      expectedStatus: 200,
      bearer: bearer,
      maxResponseBytes: 2 * 1024 * 1024,
    ) as List;
    return response
        .map((item) => CalendarTask.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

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

  Future<TaskPage> assignedFaultOperations(String bearer, int page) async =>
      TaskPage.fromJson(
        await _client.send(
          'GET',
          '/api/tasks/field-operations',
          queryParameters: {'page': '$page'},
          expectedStatus: 200,
          bearer: bearer,
          maxResponseBytes: 128 * 1024,
        ),
      );

  Future<CustomerDetail?> customerDetail(String bearer, int customerId) async {
    final response = await _client.send(
      'GET',
      '/api/customers/$customerId',
      expectedStatus: 200,
      bearer: bearer,
      maxResponseBytes: 2 * 1024 * 1024,
    );
    if (response == null || (response is Map && response.isEmpty)) return null;
    return CustomerDetail.fromJson(response as Map<String, dynamic>);
  }

  Future<List<CustomerSummary>> customerSummaries(String bearer) async {
    final response = await _client.send(
      'GET',
      '/api/customers',
      expectedStatus: 200,
      bearer: bearer,
      maxResponseBytes: 2 * 1024 * 1024,
    ) as List;
    return response
        .map((item) => CustomerSummary.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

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
