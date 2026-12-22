import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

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
  }) => _request(
    method,
    path,
    expectedStatus: expectedStatus,
    json: json,
    queryParameters: queryParameters,
    bearer: bearer,
    maxResponseBytes: maxResponseBytes,
    pdf: false,
  );

  Future<Uint8List> downloadPdf(
    String path,
    String bearer,
    Map<String, String> params,
  ) async =>
      await _request(
            'GET',
            path,
            expectedStatus: 200,
            bearer: bearer,
            queryParameters: params,
            maxResponseBytes: 8 * 1024 * 1024,
            pdf: true,
          )
          as Uint8List;

  Future<Object?> _request(
    String method,
    String path, {
    required int expectedStatus,
    Map<String, Object>? json,
    Map<String, String>? queryParameters,
    String? bearer,
    required int maxResponseBytes,
    required bool pdf,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    var refreshStarted = false;
    var closed = false;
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
        pdf,
        () {
          if (closed) throw AuthFailure.timeout;
          refreshStarted = path == '/api/auth/refresh';
        },
      ).timeout(timeout);
    } on TimeoutException {
      throw refreshStarted ? AuthFailure.refreshUncertain : AuthFailure.timeout;
    } on IOException {
      throw refreshStarted ? AuthFailure.refreshUncertain : AuthFailure.connection;
    } on FormatException {
      throw refreshStarted ? AuthFailure.refreshUncertain : AuthFailure.unexpected;
    } finally {
      closed = true;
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
    bool pdf,
    void Function() beforeSend,
  ) async {
    final uri = AppConfig.apiUri(
      baseUrl,
      path,
    ).replace(queryParameters: queryParameters);
    final request = await client.openUrl(method, uri);
    request.followRedirects = false;
    request.headers.set(
      HttpHeaders.acceptHeader,
      pdf ? 'application/pdf' : 'application/json',
    );
    if (bearer != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
    }
    beforeSend();
    if (json != null) {
      request.headers.contentType = ContentType.json;
      request.add(utf8.encode(jsonEncode(json)));
    }
    final response = await request.close();
    if (response.statusCode != expectedStatus) {
      if (path == '/api/auth/refresh') {
        throw await _refreshFailure(response);
      }
      if (path == '/api/auth/login') {
        if (response.statusCode == 428) throw AuthFailure.initialPassword;
        if (response.statusCode == 422) throw AuthFailure.passwordPolicy;
      }
      throw AuthFailure.fromStatus(response.statusCode);
    }
    if (expectedStatus == HttpStatus.noContent) return null;

    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response) {
      if (bytes.length + chunk.length > maxResponseBytes) {
        throw AuthFailure.unexpected;
      }
      bytes.add(chunk);
    }
    final data = bytes.takeBytes();
    if (pdf) {
      if (response.headers.contentType?.mimeType != 'application/pdf' ||
          response.contentLength != data.length ||
          data.length < 10 ||
          latin1.decode(data.sublist(0, 5)) != '%PDF-' ||
          !latin1
              .decode(data.sublist(data.length - 10))
              .trimRight()
              .endsWith('%%EOF')) {
        throw AuthFailure.unexpected;
      }
      return data;
    }
    return jsonDecode(utf8.decode(data));
  }

  Future<AuthFailure> _refreshFailure(HttpClientResponse response) async {
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response) {
      if (bytes.length + chunk.length > 4096) return AuthFailure.refreshUncertain;
      bytes.add(chunk);
    }
    final body = jsonDecode(utf8.decode(bytes.takeBytes()));
    if (body is! Map || body['status'] != response.statusCode) {
      return AuthFailure.refreshUncertain;
    }
    // Only the refresh endpoint validates the session without a resource ACL.
    return switch ((response.statusCode, body['code'])) {
      (401, 'UNAUTHORIZED') => AuthFailure.invalidCredentials,
      (403, 'FORBIDDEN') => AuthFailure.sessionRejected,
      (503, 'SERVICE_UNAVAILABLE') => AuthFailure.unavailable,
      (429, 'TOO_MANY_REQUESTS') => AuthFailure.rateLimited,
      _ => AuthFailure.refreshUncertain,
    };
  }
}
