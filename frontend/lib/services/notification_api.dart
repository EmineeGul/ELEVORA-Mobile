import '../core/network/api_client.dart';
import '../models/notification_page.dart';

class NotificationApi {
  const NotificationApi(this._client);
  final ApiClient _client;

  Future<NotificationReadStatus> setRead(String token, int id, bool read) async {
    final data = await _client.send(
      'PUT', '/api/notifications/$id/read',
      bearer: token,
      json: {'read': read},
      expectedStatus: 200,
    );
    return NotificationReadStatus.fromJson(data as Map<String, dynamic>);
  }

  Future<NotificationPage> list(String token, int page, Map<String, String> filters) =>
      _page(token, page, filters, markAll: false);

  Future<NotificationPage> markAllRead(String token, Map<String, String> filters) =>
      _page(token, 0, filters, markAll: true);

  Future<NotificationPage> _page(String token, int page, Map<String, String> filters,
      {required bool markAll}) async {
    final data = await _client.send(
      markAll ? 'PUT' : 'GET',
      markAll ? '/api/notifications/read-all' : '/api/notifications',
      bearer: token,
      queryParameters: {...filters, 'page': '$page'},
      expectedStatus: 200,
      maxResponseBytes: 1024 * 1024,
    );
    return NotificationPage.fromJson(data as Map<String, dynamic>);
  }
}
