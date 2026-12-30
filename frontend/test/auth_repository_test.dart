import 'dart:async';
import 'dart:convert';

import 'package:elevora_mobile/core/config/app_config.dart';
import 'package:elevora_mobile/core/constants/mobile_role.dart';
import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/core/storage/secure_store.dart';
import 'package:elevora_mobile/repositories/auth_repository.dart';
import 'package:elevora_mobile/services/auth_api.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test_fixtures.dart';

void main() {
  const origin = 'https://mobile.example.test';

  test(
    'login, remembered email, stable install ID and logout use the API contract',
    () async {
      final storage = MemorySecureStore();
      final client = ControlledClient(
        (request) async =>
            request.path.endsWith('login') ? sessionJson() : null,
      );
      final auth = MobileAuthRepository(
        AuthApi(client),
        storage,
        backendOrigin: origin,
      );
      const password = ' password with spaces ';
      final profile = await auth.login(
        'hesap@example.test',
        password,
        rememberEmail: true,
      );
      expect(profile.role, MobileRole.companyAdmin);
      final sent = client.requests.single;
      final deviceId = storage.entries[SecureField.installationId];
      expect(sent.method, 'POST');
      expect(sent.path, '/api/auth/login');
      expect(sent.json, {
        'email': 'hesap@example.test',
        'password': password,
        'deviceId': deviceId,
        'platform': 'ANDROID',
      });
      expect(base64Url.decode(deviceId!), hasLength(32));
      expect(
        storage.entries.values.any((value) => value.contains(password)),
        isFalse,
      );
      expect(await auth.rememberedEmail(), 'hesap@example.test');
      await auth.logout();
      expect(client.requests.last.path, '/api/auth/logout');
      expect(client.requests.last.bearer, 'access-1');
      expect(storage.entries[SecureField.session], isNull);
      await auth.login('another@example.test', password, rememberEmail: false);
      expect(client.requests.last.json!['deviceId'], deviceId);
      expect(await auth.rememberedEmail(), isNull);
    },
  );

  test(
    'startup clears saved credentials before revoking the previous session',
    () async {
      final storage = MemorySecureStore();
      final validation = Completer<Object?>();
      final client = ControlledClient(
        (request) async =>
            request.path.endsWith('login') ? sessionJson() : validation.future,
      );
      final auth = MobileAuthRepository(
        AuthApi(client),
        storage,
        backendOrigin: origin,
      );
      await auth.login('user@example.test', 'password', rememberEmail: false);
      final restarted = MobileAuthRepository(
        AuthApi(client),
        storage,
        backendOrigin: origin,
      );
      await restarted.discardPreviousSession();
      expect(storage.entries[SecureField.session], isNull);
      expect(client.requests.last.path, '/api/auth/logout');
      expect(client.requests.last.method, 'POST');
      expect(client.requests.last.bearer, 'access-1');
      await expectLater(
        restarted.refresh(),
        throwsA(AuthFailure.invalidCredentials),
      );
      validation.complete(null);
    },
  );

  test(
    'parallel refresh calls share one rotation and a failed refresh removes both tokens',
    () async {
      final storage = MemorySecureStore();
      final response = Completer<Object?>();
      var refreshCalls = 0;
      final client = ControlledClient((request) async {
        if (request.path.endsWith('login')) return sessionJson();
        return ++refreshCalls == 1
            ? response.future
            : AuthFailure.invalidCredentials;
      });
      final auth = MobileAuthRepository(
        AuthApi(client),
        storage,
        backendOrigin: origin,
      );
      await auth.login('user@example.test', 'password', rememberEmail: false);
      final first = auth.refresh();
      final second = auth.refresh();
      expect(identical(first, second), isTrue);
      response.complete(sessionJson(access: 'access-2', refresh: 'refresh-2'));
      await Future.wait([first, second]);
      expect(refreshCalls, 1);
      expect(client.requests[1].json, {'refreshToken': 'refresh-1'});
      expect(storage.entries[SecureField.session], contains('access-2'));
      expect(
        storage.entries[SecureField.session],
        isNot(contains('refresh-1')),
      );
      await expectLater(
        auth.refresh(),
        throwsA(AuthFailure.invalidCredentials),
      );
      expect(client.requests.last.json, {'refreshToken': 'refresh-2'});
      expect(storage.entries[SecureField.session], isNull);
    },
  );

  test(
    'startup refreshes expired credentials only to revoke and never saves them',
    () async {
      final storage = MemorySecureStore();
      final client = ControlledClient(
        (request) async => switch (request.path) {
          '/api/auth/login' => sessionJson(),
          '/api/auth/logout' =>
            request.bearer == 'access-1'
                ? AuthFailure.invalidCredentials
                : null,
          _ => sessionJson(access: 'access-2', refresh: 'refresh-2'),
        },
      );
      final auth = MobileAuthRepository(
        AuthApi(client),
        storage,
        backendOrigin: origin,
      );
      await auth.login('user@example.test', 'password', rememberEmail: false);
      final oldSession = storage.entries[SecureField.session]!;
      final restarted = MobileAuthRepository(
        AuthApi(client),
        storage,
        backendOrigin: origin,
      );
      await restarted.discardPreviousSession();
      await Future<void>.delayed(Duration.zero);
      expect(client.requests.map((request) => request.path), [
        '/api/auth/login',
        '/api/auth/logout',
        '/api/auth/refresh',
        '/api/auth/logout',
      ]);
      expect(client.requests.last.bearer, 'access-2');
      expect(storage.entries[SecureField.session], isNull);
      storage.entries[SecureField.session] = oldSession;
      final changed = MobileAuthRepository(
        AuthApi(client),
        storage,
        backendOrigin: 'https://other.example.test',
      );
      await changed.discardPreviousSession();
      expect(client.requests, hasLength(4));
      expect(storage.entries[SecureField.session], isNull);
    },
  );

  test(
    'network failure on logout clears tokens and remembered email',
    () async {
      final storage = MemorySecureStore();
      final client = ControlledClient(
        (request) async => request.path.endsWith('login')
            ? sessionJson()
            : AuthFailure.connection,
      );
      final auth = MobileAuthRepository(
        AuthApi(client),
        storage,
        backendOrigin: origin,
      );
      await auth.login('user@example.test', 'password', rememberEmail: true);
      await auth.logout();
      expect(storage.entries[SecureField.session], isNull);
      expect(await auth.rememberedEmail(), isNull);
      expect(auth.logoutUnconfirmed, isTrue);
      expect(client.requests.last.path, '/api/auth/logout');
    },
  );

  test('unknown backend roles never create a local session', () async {
    final storage = MemorySecureStore();
    final client = ControlledClient(
      (_) async => sessionJson(role: 'SUPER_ADMIN'),
    );
    final auth = MobileAuthRepository(
      AuthApi(client),
      storage,
      backendOrigin: origin,
    );
    await expectLater(
      auth.login('user@example.test', 'password', rememberEmail: true),
      throwsA(AuthFailure.forbidden),
    );
    expect(storage.entries[SecureField.session], isNull);
    expect(await auth.rememberedEmail(), isNull);
  });

  test('HTTP status mapping and debug-only development origin', () {
    expect(AuthFailure.fromStatus(400), AuthFailure.invalidInput);
    expect(AuthFailure.fromStatus(401), AuthFailure.invalidCredentials);
    expect(AuthFailure.fromStatus(403), AuthFailure.forbidden);
    expect(AuthFailure.fromStatus(429), AuthFailure.rateLimited);
    expect(AuthFailure.fromStatus(503), AuthFailure.unavailable);
    expect(AuthFailure.fromStatus(500), AuthFailure.unexpected);
    expect(
      () => AppConfig.apiUri('http://other.example.test', '/api/auth/me'),
      throwsFormatException,
    );
    expect(
      AppConfig.apiUri(
        'https://mobile.example.test',
        '/api/auth/me',
      ).toString(),
      'https://mobile.example.test/api/auth/me',
    );
  });
}
