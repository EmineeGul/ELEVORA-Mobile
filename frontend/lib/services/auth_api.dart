import '../core/network/api_client.dart';
import '../models/auth_models.dart';

class AuthApi {
  const AuthApi(this._http);

  final ApiClient _http;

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

  Future<void> logout(String accessToken) async {
    await _http.send(
      'POST',
      '/api/auth/logout',
      expectedStatus: 204,
      bearer: accessToken,
    );
  }
}
