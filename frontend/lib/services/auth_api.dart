import '../core/network/api_client.dart';
import '../core/errors/auth_failure.dart';
import '../models/auth_models.dart';

class AuthApi {
  const AuthApi(this._http);

  final ApiClient _http;

  static const _approvals = '/api/notification-preferences/approvals';

  Future<Map<String, bool>> categories(String token) async {
    final data = await _http.send('GET', '/api/notification-preferences',
        expectedStatus: 200, bearer: token);
    if (data case {'tasks': final bool tasks, 'maintenance': final bool maintenance}) {
      return {'tasks': tasks, 'maintenance': maintenance};
    }
    throw AuthFailure.unexpected;
  }

  Future<void> setCategory(String token, String key, bool value) async {
    await _http.send('PUT', '/api/notification-preferences',
        expectedStatus: 204, bearer: token, json: {key: value});
  }

  Future<bool> approvalNotifications(String token) async {
    final response = await _http.send('GET', _approvals, expectedStatus: 200, bearer: token);
    if (response case {'enabled': final bool enabled}) return enabled;
    throw AuthFailure.unexpected;
  }

  Future<void> saveApprovalNotifications(String token, bool enabled) async {
    await _http.send('PUT', _approvals,
        expectedStatus: 204, bearer: token, json: {'enabled': enabled});
  }

  Future<AuthSession> login(LoginRequest request) async => AuthSession.fromJson(
    await _http.send(
      'POST',
      '/api/auth/login',
      expectedStatus: 200,
      json: request.toJson(),
    ),
  );

  Future<AuthSession> refresh(String refreshToken) async =>
      AuthSession.fromJson(
        await _http.send(
          'POST',
          '/api/auth/refresh',
          expectedStatus: 200,
          json: {'refreshToken': refreshToken},
        ),
      );

  Future<AuthProfile> me(String accessToken) async => AuthProfile.fromJson(
    await _http.send(
      'GET',
      '/api/auth/me',
      expectedStatus: 200,
      bearer: accessToken,
    ),
  );

  Future<SessionInfo> currentSession(String accessToken) async =>
      SessionInfo.fromJson(await _http.send(
        'GET',
        '/api/auth/session',
        expectedStatus: 200,
        bearer: accessToken,
      ));

  Future<void> changePassword(String accessToken, String current, String next) async {
    await _http.send(
      'POST',
      '/api/auth/password',
      expectedStatus: 204,
      bearer: accessToken,
      json: {'currentPassword': current, 'newPassword': next},
    );
  }

  Future<void> logout(String accessToken) async {
    await _http.send(
      'POST',
      '/api/auth/logout',
      expectedStatus: 204,
      bearer: accessToken,
    );
  }
}
