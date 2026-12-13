import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/core/network/api_client.dart';
import 'package:elevora_mobile/core/storage/secure_store.dart';

Map<String, Object> profileJson([String role = 'COMPANY_ADMIN']) => {
  'userId': 10,
  'crmUserId': 20,
  'firstName': 'Deneme',
  'lastName': 'Hesabı',
  'email': 'hesap@example.test',
  'organizationId': 30,
  'organizationName': 'Deneme Şirketi',
  'role': role,
};

Map<String, Object> sessionJson({
  String role = 'COMPANY_ADMIN',
  String access = 'access-1',
  String refresh = 'refresh-1',
}) => {
  'user': profileJson(role),
  'accessToken': access,
  'refreshToken': refresh,
  'tokenType': 'Bearer',
  'expiresIn': 900,
};

typedef RecordedRequest = ({
  String method,
  String path,
  int expectedStatus,
  Map<String, Object>? json,
  String? bearer,
});

class ControlledClient extends ApiClient {
  ControlledClient(this.respond) : super('https://mobile.example.test');

  final Future<Object?> Function(RecordedRequest) respond;
  final requests = <RecordedRequest>[];

  @override
  Future<Object?> send(
    String method,
    String path, {
    required int expectedStatus,
    Map<String, Object>? json,
    Map<String, String>? queryParameters,
    String? bearer,
    int maxResponseBytes = 64 * 1024,
  }) async {
    final request = (
      method: method,
      path: path,
      expectedStatus: expectedStatus,
      json: json,
      bearer: bearer,
    );
    requests.add(request);
    final result = await respond(request);
    if (result is AuthFailure) throw result;
    return result;
  }
}

class MemorySecureStore implements SecureStore {
  final entries = <SecureField, String>{};

  @override
  Future<String?> read(SecureField field) async => entries[field];

  @override
  Future<void> write(SecureField field, String value) async =>
      entries[field] = value;

  @override
  Future<void> delete(SecureField field) async => entries.remove(field);
}
