import 'dart:async';
import 'dart:convert';

import 'package:elevora_mobile/core/constants/mobile_role.dart';
import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/core/storage/secure_store.dart';
import 'package:elevora_mobile/main.dart';
import 'package:elevora_mobile/repositories/auth_repository.dart';
import 'package:elevora_mobile/services/auth_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';

import 'auth_test_fixtures.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    ControlledClient client,
    MemorySecureStore storage, {
    Size size = const Size(390, 844),
    double textScale = 1,
    ValueChanged<MobileRole>? onRole,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ElevoraApp(
        repository: MobileAuthRepository(
          AuthApi(client),
          storage,
          backendOrigin: client.baseUrl,
        ),
        onAuthenticated: onRole == null ? null : (_, role) => onRole(role),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Türkçe uygulama yerelleştirmeleri yüklenir', (tester) async {
    await open(
      tester,
      ControlledClient((_) async => null),
      MemorySecureStore(),
    );
    final context = tester.element(find.byType(Scaffold).first);
    expect(Localizations.localeOf(context), const Locale('tr', 'TR'));
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'İptal');
    expect(CupertinoLocalizations.of(context).cancelButtonLabel, 'İptal');
    expect(WidgetsLocalizations.of(context).textDirection, TextDirection.ltr);
  });

  Future<void> makeVisible(WidgetTester tester, Finder field) async {
    await tester.scrollUntilVisible(
      field,
      90,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> fill(
    WidgetTester tester, {
    String email = '  hesap@example.test  ',
  }) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, email);
    await tester.enterText(fields.last, ' şifre ');
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.widgetWithText(ElevatedButton, 'Giriş Yap');
    await makeVisible(tester, button);
    await tester.tap(button);
    await tester.pump();
  }

  testWidgets('İlk girişte şifreler eşleşmeden istek gönderilmez', (tester) async {
    final client = ControlledClient((request) async {
      if (!request.json!.containsKey('newPassword')) throw AuthFailure.initialPassword;
      throw AuthFailure.passwordPolicy;
    });
    await open(tester, client, MemorySecureStore());
    await fill(tester);
    await submit(tester);
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(2), 'example');
    final button = find.widgetWithText(ElevatedButton, 'Şifreyi Değiştir ve Giriş Yap');
    await makeVisible(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(client.requests, hasLength(1));
    await tester.enterText(fields.last, 'example');
    await makeVisible(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(client.requests.last.json?['confirmation'], 'example');
    expect(find.text(AuthFailure.passwordPolicy.message), findsOneWidget);
  });

  for (final online in [true, false]) {
    const role = 'COMPANY_ADMIN';
    testWidgets(
      '$role opens the verification screen and logs out (online: $online)',
      (tester) async {
        final storage = MemorySecureStore();
        final client = ControlledClient((request) async {
          if (request.path == '/api/auth/logout') {
            return online ? null : AuthFailure.connection;
          }
          return {
            ...sessionJson(role: role),
            'user': {...profileJson(role), 'crmUserId': null},
          };
        });
        await open(tester, client, storage);
        await fill(tester);
        await submit(tester);
        await tester.pumpAndSettle();
        expect(find.text('Oturum doğrulandı'), findsOneWidget);
        expect(find.text(role), findsOneWidget);
        await tester.tap(find.text('Çıkış yap'));
        await tester.pumpAndSettle();
        expect(client.requests.last.path, '/api/auth/logout');
        expect(find.text('Oturum doğrulandı'), findsNothing);
        expect(find.byType(TextFormField), findsNWidgets(2));
        expect(storage.entries[SecureField.session], isNull);
        expect(storage.entries[SecureField.rememberedEmail], isNull);
      },
    );
  }

  testWidgets(
    'corporate copy, real fields, unchecked remember and password visibility',
    (tester) async {
      await open(
        tester,
        ControlledClient((_) async => null),
        MemorySecureStore(),
      );
      expect(find.text('ELEVORA Mobile'), findsOneWidget);
      expect(find.text('Hoş Geldiniz'), findsOneWidget);
      expect(
        find.text(
          'Hesabınıza giriş yaparak görevlerinizi ve bakım süreçlerinizi yönetin.',
        ),
        findsOneWidget,
      );
      expect(find.byType(Image), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
      final password = find.byType(EditableText).last;
      expect(tester.widget<EditableText>(password).obscureText, isTrue);
      await tester.tap(find.byTooltip('Şifreyi göster'));
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(password).obscureText, isFalse);
      await tester.tap(find.byTooltip('Şifreyi gizle'));
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(password).obscureText, isTrue);
    },
  );

  testWidgets('empty and invalid forms never send an API request', (
    tester,
  ) async {
    final client = ControlledClient((_) async => null);
    await open(tester, client, MemorySecureStore());
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text('E-posta adresinizi giriniz.'), findsOneWidget);
    expect(find.text('Şifrenizi giriniz.'), findsOneWidget);
    await fill(tester, email: 'not-an-email');
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text('Geçerli bir e-posta adresi giriniz.'), findsOneWidget);
    expect(client.requests, isEmpty);
  });

  testWidgets('remembered email is restored and clearing checkbox deletes it', (
    tester,
  ) async {
    final storage = MemorySecureStore()
      ..entries[SecureField.rememberedEmail] = 'saved@example.test';
    await open(tester, ControlledClient((_) async => null), storage);
    expect(find.text('saved@example.test'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.tap(find.text('Beni Hatırla'));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    expect(storage.entries[SecureField.rememberedEmail], isNull);
  });

  testWidgets(
    'cold launch with saved tokens and offline backend requires a password',
    (tester) async {
      final storage = MemorySecureStore();
      final revocation = Completer<Object?>();
      final client = ControlledClient((_) => revocation.future);
      storage.entries[SecureField.session] = jsonEncode({
        'origin': client.baseUrl,
        'accessToken': 'previous-access',
        'refreshToken': 'previous-refresh',
      });
      storage.entries[SecureField.rememberedEmail] = 'saved@example.test';
      final roles = <MobileRole>[];
      await open(tester, client, storage, onRole: roles.add);
      expect(client.requests.single.path, '/api/auth/logout');
      expect(storage.entries[SecureField.session], isNull);
      expect(roles, isEmpty);
      expect(find.text('saved@example.test'), findsOneWidget);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).last)
            .controller
            .text,
        isEmpty,
      );
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNotNull,
      );
      revocation.complete(AuthFailure.connection);
      await tester.pumpAndSettle();
      expect(find.text('Hoş Geldiniz'), findsOneWidget);
    },
  );

  testWidgets('password help and support show Turkish dialogs', (tester) async {
    await open(
      tester,
      ControlledClient((_) async => null),
      MemorySecureStore(),
    );
    await tester.tap(find.text('Şifremi Unuttum'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Şifrenizi sıfırlamak için şirket yöneticinizle iletişime geçiniz.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    final support = find.text('Yöneticinizle iletişime geçin');
    await makeVisible(tester, support);
    await tester.tap(support);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Giriş konusunda yardım almak için şirket yöneticinizle iletişime geçiniz.',
      ),
      findsOneWidget,
    );
  });

  for (final (code, role) in [
    ('COMPANY_ADMIN', MobileRole.companyAdmin),
    ('FIELD_PERSONNEL', MobileRole.fieldPersonnel),
  ]) {
    testWidgets('$code reaches the navigation callback after verified login', (
      tester,
    ) async {
      final client = ControlledClient((_) async => sessionJson(role: code));
      final storage = MemorySecureStore();
      final roles = <MobileRole>[];
      await open(tester, client, storage, onRole: roles.add);
      await fill(tester);
      await tester.tap(find.byType(Checkbox));
      await submit(tester);
      await tester.pumpAndSettle();
      expect(roles, [role]);
      expect(client.requests.single.json!['email'], 'hesap@example.test');
      expect(client.requests.single.json!['password'], ' şifre ');
      expect(
        storage.entries[SecureField.rememberedEmail],
        'hesap@example.test',
      );
      expect(find.text('Oturumunuz doğrulandı.'), findsOneWidget);
    });
  }

  testWidgets('pending login shows progress and cannot be submitted twice', (
    tester,
  ) async {
    final result = Completer<Object?>();
    final client = ControlledClient((_) => result.future);
    await open(tester, client, MemorySecureStore());
    await fill(tester);
    await submit(tester);
    final button = find.byType(ElevatedButton);
    expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    expect(client.requests, hasLength(1));
    result.complete(AuthFailure.invalidCredentials);
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(button).onPressed, isNotNull);
  });

  for (final failure in [
    AuthFailure.invalidCredentials,
    AuthFailure.forbidden,
    AuthFailure.unavailable,
    AuthFailure.rateLimited,
    AuthFailure.connection,
    AuthFailure.timeout,
  ]) {
    testWidgets(
      '${failure.name} shows the Turkish message and leaves the form usable',
      (tester) async {
        await open(
          tester,
          ControlledClient((_) async => failure),
          MemorySecureStore(),
        );
        await fill(tester);
        await submit(tester);
        await tester.pumpAndSettle();
        expect(find.text(failure.message), findsOneWidget);
        expect(
          tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
          isNotNull,
        );
      },
    );
  }

  testWidgets('unsupported role is denied with no navigation', (tester) async {
    final storage = MemorySecureStore();
    final roles = <MobileRole>[];
    final client = ControlledClient(
      (_) async => sessionJson(role: 'SUPER_ADMIN'),
    );
    await open(tester, client, storage, onRole: roles.add);
    await fill(tester);
    await submit(tester);
    await tester.pumpAndSettle();
    expect(find.text(AuthFailure.forbidden.message), findsOneWidget);
    expect(roles, isEmpty);
    expect(storage.entries[SecureField.session], isNull);
  });

  for (final size in [
    const Size(320, 568),
    const Size(360, 800),
    const Size(390, 844),
    const Size(412, 915),
  ]) {
    testWidgets('layout at ${size.width.toInt()}x${size.height.toInt()}', (
      tester,
    ) async {
      await open(
        tester,
        ControlledClient((_) async => null),
        MemorySecureStore(),
        size: size,
      );
      await makeVisible(tester, find.textContaining('© 2026 ELEVORA'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'large text and keyboard inset keep the fields and action accessible',
    (tester) async {
      await open(
        tester,
        ControlledClient((_) async => null),
        MemorySecureStore(),
        size: const Size(320, 568),
        textScale: 1.8,
      );
      final password = find.byType(TextFormField).last;
      await makeVisible(tester, password);
      await tester.showKeyboard(password);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      final action = find.widgetWithText(ElevatedButton, 'Giriş Yap');
      await makeVisible(tester, action);
      expect(action.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
