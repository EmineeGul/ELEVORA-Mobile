import '../core/network/api_client.dart';
import 'auth_repository.dart';
import 'attachment_repository.dart';

abstract interface class MaterialRepository {
  Future<Fields> fetch([Fields? command]);
}

class MobileMaterials implements MaterialRepository {
  MobileMaterials(this.api, this.auth, int task)
    : path = '/api/tasks/$task/materials';
  final ApiClient api;
  final MobileAuthRepository auth;
  final String path;
  @override
  Future<Fields> fetch([Fields? command]) async {
    final result = await auth.authorized(
      (token) => api.send(
        command == null ? 'GET' : 'PUT',
        path,
        expectedStatus: 200,
        bearer: token,
        json: command?.cast<String, Object>(),
        maxResponseBytes: 4 * 1024 * 1024,
      ),
    );
    return result as Fields;
  }
}
