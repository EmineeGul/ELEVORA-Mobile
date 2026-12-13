import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/app_config.dart';
import '../errors/auth_failure.dart';

class ApiClient {
  const ApiClient(this.baseUrl, {this.timeout = AppConfig.requestTimeout});

  final String baseUrl;
  final Duration timeout;

  Future<Object?> send(
    String method,
    String path, {
    required int expectedStatus,
    Map<String, Object>? json,
    Map<String, String>? queryParameters,
    String? bearer,
    int maxResponseBytes = 64 * 1024,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      return await _send(
        client,
        method,
        path,
        expectedStatus,
        json,
        bearer,
        queryParameters,
        maxResponseBytes,
      ).timeout(timeout);
    } on TimeoutException {
      throw AuthFailure.timeout;
    } on IOException {
      throw AuthFailure.connection;
    } on FormatException {
      throw AuthFailure.unexpected;
    } finally {
      client.close(force: true);
    }
  }

  Future<Object?> _send(
    HttpClient client,
    String method,
    String path,
    int expectedStatus,
    Map<String, Object>? json,
    String? bearer,
    Map<String, String>? queryParameters,
    int maxResponseBytes,
  ) async {
    final uri = AppConfig.apiUri(
      baseUrl,
      path,
    ).replace(queryParameters: queryParameters);
    final request = await client.openUrl(method, uri);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (bearer != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
    }
    if (json != null) {
      request.headers.contentType = ContentType.json;
      request.add(utf8.encode(jsonEncode(json)));
    }
    final response = await request.close();
    if (response.statusCode != expectedStatus) {
      throw AuthFailure.fromStatus(response.statusCode);
    }
    if (expectedStatus == HttpStatus.noContent) return null;

    final bytes = <int>[];
    await for (final chunk in response) {
      if (bytes.length + chunk.length > maxResponseBytes) {
        throw AuthFailure.unexpected;
      }
      bytes.addAll(chunk);
    }
    return jsonDecode(utf8.decode(bytes));
  }
}
