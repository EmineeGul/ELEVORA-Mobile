import '../models/notification_page.dart';
import '../services/notification_api.dart';
import 'auth_repository.dart';

class NotificationRepository {
  const NotificationRepository(this._api, this._auth);
  final NotificationApi _api;
  final MobileAuthRepository _auth;

  Future<NotificationPage> list(int page, Map<String, String> filters) =>
      _auth.authorized((token) => _api.list(token, page, filters));

  Future<NotificationPage> markAllRead(Map<String, String> filters) =>
      _auth.authorized((token) => _api.markAllRead(token, filters));

  Future<NotificationReadStatus> setRead(int id, bool read) =>
      _auth.authorized((token) => _api.setRead(token, id, read));
}
