import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/core/network/api_client.dart';
import 'package:elevora_mobile/core/storage/secure_store.dart';
import 'package:elevora_mobile/main.dart';
import 'package:elevora_mobile/providers/auth_provider.dart';
import 'package:elevora_mobile/providers/fault_service_provider.dart';
import 'package:elevora_mobile/providers/maintenance_provider.dart';
import 'package:elevora_mobile/repositories/auth_repository.dart';
import 'package:elevora_mobile/repositories/task_detail_repository.dart';
import 'package:elevora_mobile/services/auth_api.dart';
import 'package:elevora_mobile/services/task_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test_fixtures.dart';

class _Loopback extends HttpOverrides {}

// The fake replaces the platform boundary only. Keystore requires a device.
class _Store extends AndroidSecureStore {
  final fields = <SecureField, String>{};
  final drafts = <String, String>{};
  bool failReplacement = false;

  @override
  Future<String?> read(SecureField field) async => fields[field];

  @override
  Future<void> write(SecureField field, String value) async {
    if (failReplacement &&
        field == SecureField.session &&
        value.contains('replacement')) {
      throw StateError('interrupted write');
    }
    fields[field] = value;
  }

  @override
  Future<void> delete(SecureField field) async {
    fields.remove(field);
  }

  @override
  Future<String?> readDraft(String scope) async => drafts[scope];

  @override
  Future<void> writeDraft(String scope, String? value) async {
    if (value == null) {
      drafts.remove(scope);
    } else {
      drafts[scope] = value;
    }
  }
}

void main() {
  late _Store store;
  late ControlledClient client;
  late Future<Object?> Function(RecordedRequest) respond;
  late MobileAuthRepository auth;
  MobileAuthRepository restart() => MobileAuthRepository(
    AuthApi(client),
    store,
    backendOrigin: client.baseUrl,
  );
  Future<void> login() async {
    await auth.login('test@example.test', 'fixture', rememberEmail: false);
  }

  int rotations() =>
      client.requests.where((r) => r.path.endsWith('/refresh')).length;
  setUp(() {
    store = _Store();
    respond = (_) async => sessionJson();
    client = ControlledClient((r) => respond(r));
    auth = restart();
  });

  test(
    'concurrent and delayed 401 share one rotation, retry at most once',
    () async {
      await login();
      final lateResponse = Completer<void>();
      final rotated = Completer<Object?>();
      respond = (_) => rotated.future;
      var tries = 0;
      Future<String> send(String token) async {
        tries++;
        if (token == 'access-1') throw AuthFailure.invalidCredentials;
        return token;
      }

      final delayed = auth.authorized((token) async {
        await lateResponse.future;
        return send(token);
      });
      final burst = List.generate(6, (_) => auth.authorized(send));
      await Future<void>.delayed(Duration.zero);
      expect(rotations(), 1);
      rotated.complete(sessionJson(access: 'next', refresh: 'new'));
      expect(await Future.wait(burst), everyElement('next'));
      lateResponse.complete();
      expect(await delayed, 'next');
      expect(tries, 14);
      expect(rotations(), 1);
      respond = (_) async => sessionJson(access: 'another', refresh: 'last');
      var rejected = 0;
      await expectLater(
        auth.authorized<String>((_) async {
          rejected++;
          throw AuthFailure.invalidCredentials;
        }),
        throwsA(AuthFailure.verificationFailed),
      );
      expect(rejected, 2);
      expect(rotations(), 2);
    },
  );

  test('resource 403 and transport failures keep the original pair', () async {
    await login();
    final saved = store.fields[SecureField.session];
    respond = (_) async => AuthFailure.forbidden;
    await expectLater(auth.fetchProfile(), throwsA(AuthFailure.forbidden));
    expect(rotations(), 0);
    for (final failure in [
      AuthFailure.connection,
      AuthFailure.timeout,
      AuthFailure.unavailable,
    ]) {
      respond = (_) async => failure;
      await expectLater(auth.refresh(), throwsA(failure));
      expect(store.fields[SecureField.session], saved);
    }
    respond = (_) async => AuthFailure.sessionRejected;
    await expectLater(auth.refresh(), throwsA(AuthFailure.invalidCredentials));
    expect(store.fields[SecureField.session], isNull);
  });

  for (final interrupted in [true, false]) {
    test(
      'uncertain rotation cannot replay after restart, interrupted write $interrupted',
      () async {
        await login();
        store.failReplacement = interrupted;
        respond = (r) async {
          if (r.path.endsWith('/me')) return AuthFailure.invalidCredentials;
          if (!interrupted) return AuthFailure.refreshUncertain;
          return sessionJson(access: 'replacement', refresh: 'new');
        };
        await expectLater(
          auth.refresh(),
          throwsA(
            interrupted
                ? AuthFailure.verificationFailed
                : AuthFailure.refreshUncertain,
          ),
        );
        final pair = jsonDecode(store.fields[SecureField.session]!);
        expect(pair['refreshPending'], isTrue);
        expect(pair['accessToken'], 'access-1');
        expect(pair['refreshToken'], 'refresh-1');
        await expectLater(
          restart().restoreSession(),
          throwsA(AuthFailure.refreshUncertain),
        );
        expect(rotations(), 1);
      },
    );
  }

  test('logout during refresh only revokes the rotated session', () async {
    await login();
    final reply = Completer<Object?>();
    respond = (r) async => r.path.endsWith('/refresh') ? reply.future : null;
    final rotation = expectLater(
      auth.refresh(),
      throwsA(AuthFailure.verificationFailed),
    );
    await Future<void>.delayed(Duration.zero);
    final closing = auth.logout();
    reply.complete(sessionJson(access: 'next', refresh: 'new'));
    await Future.wait([rotation, closing]);
    expect(client.requests.last.bearer, 'next');
    expect(store.fields[SecureField.session], isNull);
    expect(await restart().restoreSession(), isNull);
  });

  test(
    'offline logout removes credentials and never uses a later login for revocation',
    () async {
      await login();
      respond = (_) async => AuthFailure.connection;
      final provider = AuthProvider(auth);
      await provider.logout();
      expect(provider.failure, AuthFailure.logoutUnconfirmed);
      expect(store.fields[SecureField.session], isNull);
      expect(
        store.fields[SecureField.logoutNotice],
        isNot(contains('accessToken')),
      );
      await expectLater(
        restart().restoreSession(),
        throwsA(AuthFailure.logoutUnconfirmed),
      );
      respond = (_) async =>
          sessionJson(access: 'other', refresh: 'other-refresh');
      await login();
      expect(
        client.requests.where((r) => r.path.endsWith('/logout')),
        hasLength(1),
      );
      expect(await auth.authorized((token) async => token), 'other');
      provider.dispose();
    },
  );

  test(
    'offline startup denies access, then expired token restores through refresh',
    () async {
      await login();
      auth = restart();
      respond = (_) async => AuthFailure.connection;
      await expectLater(auth.restoreSession(), throwsA(AuthFailure.connection));
      await expectLater(
        auth.fetchProfile(),
        throwsA(AuthFailure.invalidCredentials),
      );
      respond = (r) async => r.path.endsWith('/refresh')
          ? sessionJson(access: 'next', refresh: 'new')
          : r.bearer == 'next'
          ? profileJson()
          : AuthFailure.invalidCredentials;
      expect((await auth.restoreSession())?.userId, 10);
      expect(rotations(), 1);
      final pair = jsonDecode(store.fields[SecureField.session]!);
      expect(pair['accessToken'], 'next');
      expect(pair['refreshToken'], 'new');
    },
  );

  test(
    'failed resume blocks protected calls and stale reply cannot revive logout',
    () async {
      final provider = AuthProvider(auth);
      await provider.initializeLogin();
      await provider.login('test@example.test', 'fixture', rememberEmail: false);
      expect(provider.profile?.userId, 10);
      respond = (_) async => AuthFailure.unavailable;
      await provider.verifyOnResume();
      expect(provider.profile, isNotNull);
      expect(provider.verificationRequired, isTrue);
      final count = client.requests.length;
      await expectLater(
        provider.currentSession(),
        throwsA(AuthFailure.verificationFailed),
      );
      expect(client.requests, hasLength(count));
      final reply = Completer<Object?>();
      respond = (r) async => r.path.endsWith('/me') ? reply.future : null;
      final check = provider.verifyOnResume();
      await provider.verifyOnResume();
      expect(client.requests, hasLength(count + 1));
      await provider.logout();
      reply.complete(profileJson());
      await check;
      expect(provider.profile, isNull);
      expect(store.fields[SecureField.session], isNull);
      provider.dispose();
    },
  );

  test(
    'refresh needs matching status and code before clearing a session',
    () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        try {
          final origin = 'http://127.0.0.1:${server.port}';
          final api = AuthApi(ApiClient(origin));
          var status = 401;
          var code = 'UNKNOWN';
          server.listen((request) async {
            await request.drain<void>();
            request.response.statusCode = status;
            request.response.write(
              jsonEncode({'status': status, 'code': code}),
            );
            await request.response.close();
          });
          for (final entry in [
            (401, 'UNKNOWN', AuthFailure.refreshUncertain),
            (403, 'UNAUTHORIZED', AuthFailure.refreshUncertain),
            (503, 'SERVICE_UNAVAILABLE', AuthFailure.unavailable),
            (401, 'UNAUTHORIZED', AuthFailure.invalidCredentials),
            (403, 'FORBIDDEN', AuthFailure.sessionRejected),
          ]) {
            status = entry.$1;
            code = entry.$2;
            await expectLater(api.refresh('fixture'), throwsA(entry.$3));
          }
        } finally {
          await server.close(force: true);
        }
      }, _Loopback());
    },
  );

  testWidgets(
    'offline cold start removes credentials and requires explicit login',
    (tester) async {
      final stored = jsonEncode({
        'origin': client.baseUrl,
        'accessToken': 'fixture-access',
        'refreshToken': 'fixture-refresh',
      });
      store.fields[SecureField.session] = stored;
      respond = (_) async => AuthFailure.connection;
      await tester.pumpWidget(ElevoraApp(repository: restart()));
      await tester.pumpAndSettle();
      expect(client.requests.single.path, '/api/auth/logout');
      expect(client.requests.single.bearer, 'fixture-access');
      expect(store.fields[SecureField.session], isNull);
      expect(find.text('Tekrar Dene'), findsNothing);
      expect(find.text('Oturum doğrulandı'), findsNothing);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(rotations(), 0);
    },
  );

  testWidgets(
    'cold start and repeated lifecycle events verify once per return',
    (tester) async {
      store.fields[SecureField.session] = jsonEncode({
        'origin': client.baseUrl,
        'accessToken': 'fixture-access',
        'refreshToken': 'fixture-refresh',
      });
      final profile = {...profileJson(), 'crmUserId': null};
      respond = (r) async => switch (r.path) {
        '/api/auth/logout' => null,
        '/api/auth/login' => {...sessionJson(), 'user': profile},
        '/api/auth/me' => profile,
        _ => throw StateError(r.path),
      };
      await tester.pumpWidget(ElevoraApp(repository: restart()));
      await tester.pumpAndSettle();
      expect(client.requests.single.path, '/api/auth/logout');
      expect(store.fields[SecureField.session], isNull);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'test@example.test');
      await tester.enterText(fields.last, 'fixture');
      final button = find.widgetWithText(ElevatedButton, 'Giriş Yap');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5),
      );
      expect(find.text('Oturum doğrulandı'), findsOneWidget);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5),
      );
      expect(
        client.requests.where((r) => r.path.endsWith('/me')),
        hasLength(1),
      );
      expect(client.requests.last.bearer, 'access-1');
      expect(find.text('Oturum doğrulandı'), findsOneWidget);
      expect(rotations(), 0);
    },
  );

  for (final type in ['bakim', 'ariza', 'kontrol']) {
    test(
      'draft survives failed save and is scoped by owner, organization, task and version: $type',
      () async {
        var user = 10;
        var organization = 30;
        var fail = true;
        final maintenance = type == 'bakim';
        final kind = maintenance ? 'maintenance' : 'fault_service';
        respond = (r) async {
          if (r.path.endsWith('/login')) {
            return {
              ...sessionJson(),
              'user': {
                ...profileJson(),
                'userId': user,
                'organizationId': organization,
              },
            };
          }
          if (r.path.endsWith('/logout')) return null;
          if (r.method == 'PUT' && fail) return AuthFailure.connection;
          return {
            'task': {
              'task': {
                'id': 4,
                'title': 'Form',
                'number': 'TEST',
                'type': type,
                'status': 'devam_ediyor',
                'priority': 'orta',
                'overdue': false,
              },
              'planning': {'startedAt': '2026-12-14T09:00:00'},
              'checklist': [],
              'history': {'items': [], 'hasNext': false, 'page': 0},
              'action': 'CONTINUE',
              'unread': 0,
            },
            'editable': true,
            'report': <String, dynamic>{},
            'draft': {
              'operations': [],
              (maintenance ? 'answers' : 'checks'): [],
              ...?r.json,
              'version': r.method == 'PUT' ? 1 : 0,
            },
            'categories': [
              {
                'id': 2,
                'title': 'Kategori',
                'items': [
                  {
                    'id': 8,
                    'title': 'Kontrol',
                    'required': true,
                    'allowsNotApplicable': true,
                  },
                ],
              },
            ],
            'photos': [],
            'materials': [],
          };
        };
        await login();
        final repo = MobileTaskDetailRepository(TaskApi(client), auth);
        final old = auth.localDraft(4, kind)!;
        if (maintenance) {
          final form = MaintenanceProvider(4, repo);
          await form.load();
          form.setField('followUpNotes', 'not');
          form.setAnswer(8, 'result', 'CONFORMING');
          expect(await form.save(), isFalse);
          form.dispose();
        } else {
          final form = FaultServiceProvider(4, repo);
          await form.load();
          form.change('inspection', 'not');
          form.changeCheck(8, 'result', 'PASSED');
          expect(await form.save(), isFalse);
          form.dispose();
        }
        expect(await old.read(0), isNotNull);
        expect(await old.read(1), isNull);
        expect(await auth.localDraft(5, kind)!.read(0), isNull);
        await auth.logout();
        expect(await old.read(0), isNull);
        user++;
        await login();
        expect(await auth.localDraft(4, kind)!.read(0), isNull);
        user--;
        organization++;
        await login();
        expect(await auth.localDraft(4, kind)!.read(0), isNull);
        organization--;
        auth = restart();
        await login();
        final reopened = MobileTaskDetailRepository(TaskApi(client), auth);
        fail = false;
        if (maintenance) {
          final form = MaintenanceProvider(4, reopened);
          await form.load();
          expect(form.fields['followUpNotes'], 'not');
          expect(form.result(8), 'CONFORMING');
          expect(form.dirty, isTrue);
          expect(await form.save(), isTrue);
          form.dispose();
        } else {
          final form = FaultServiceProvider(4, reopened);
          await form.load();
          expect(form.fields['inspection'], 'not');
          expect(form.checks[8]?['result'], 'PASSED');
          expect(form.dirty, isTrue);
          expect(await form.save(), isTrue);
          form.dispose();
        }
        expect(store.drafts, isEmpty);
      },
    );
  }
}
