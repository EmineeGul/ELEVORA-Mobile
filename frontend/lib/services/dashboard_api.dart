import '../core/network/api_client.dart';
import '../models/dashboard_summary.dart';

class DashboardApi {
  const DashboardApi(this._client);
  final ApiClient _client;

  Future<DashboardSummary> summary(String bearer) async =>
      DashboardSummary.fromJson(
        await _client.send(
          'GET',
          '/api/dashboard/summary',
          expectedStatus: 200,
          bearer: bearer,
        ),
      );
}
