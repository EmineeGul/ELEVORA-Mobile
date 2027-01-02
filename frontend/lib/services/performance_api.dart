import '../core/network/api_client.dart';
import '../models/performance.dart';

class PerformanceApi {
  const PerformanceApi(this.client);
  final ApiClient client;

  Future<PersonalPerformance> fetch(String token, String period, DateTime? date) async =>
      PersonalPerformance.fromJson(await client.send(
        'GET',
        '/api/performance/me',
        expectedStatus: 200,
        bearer: token,
        queryParameters: {
          'period': period,
          if (date != null) 'date': date.toIso8601String().split('T').first,
        },
      ));
}
