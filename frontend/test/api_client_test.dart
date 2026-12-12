import 'dart:async';
import 'dart:io';

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a socket error becomes a connection failure and closes the transport',
    () async {
      final transport = _FailingClient(
        () async => throw const SocketException('Offline'),
      );
      await HttpOverrides.runZoned(() async {
        await expectLater(
          const ApiClient(
            'https://mobile.example.test',
          ).send('GET', '/api/auth/me', expectedStatus: 200),
          throwsA(AuthFailure.connection),
        );
      }, createHttpClient: (_) => transport);
      expect(transport.closed, isTrue);
    },
  );

  test('the request deadline cancels a stalled transport', () async {
    final transport = _FailingClient(
      () => Completer<HttpClientRequest>().future,
    );
    await HttpOverrides.runZoned(() async {
      await expectLater(
        const ApiClient(
          'https://mobile.example.test',
          timeout: Duration(milliseconds: 20),
        ).send('GET', '/api/auth/me', expectedStatus: 200),
        throwsA(AuthFailure.timeout),
      );
    }, createHttpClient: (_) => transport);
    expect(transport.closed, isTrue);
  });
}

class _FailingClient implements HttpClient {
  _FailingClient(this.openRequest);
  final Future<HttpClientRequest> Function() openRequest;
  bool closed = false;

  @override
  set connectionTimeout(Duration? value) {}

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) => openRequest();

  @override
  void close({bool force = false}) => closed = force;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
