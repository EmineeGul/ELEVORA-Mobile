import 'dart:async';

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/main.dart';
import 'package:elevora_mobile/models/dashboard_summary.dart';
import 'package:elevora_mobile/repositories/auth_repository.dart';
import 'package:elevora_mobile/repositories/dashboard_repository.dart';
import 'package:elevora_mobile/services/auth_api.dart';
import 'package:elevora_mobile/widgets/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test_fixtures.dart';

class DashboardFixture implements DashboardRepository {
  int calls = 0;
  final first = Completer<DashboardSummary>();

  @override
  Future<DashboardSummary> summary() =>
      ++calls == 1 ? first.future : Future.value(empty);
}

final empty = DashboardSummary(
  date: DateTime(2026, 12, 13),
  total: 0,
  pending: 0,
  inProgress: 0,
  completed: 0,
  unread: 2,
  urgentCount: 0,
  urgent: [],
  today: [],
  maintenance: [],
);

void main() {
  test('progress uses completed tasks and allows an empty day', () {
    expect(empty.progress, 0);
    final data = DashboardSummary.fromJson({
      'date': '2026-12-13',
      'total': 8,
      'pending': 3,
      'inProgress': 2,
      'completed': 3,
      'unread': 0,
      'urgentCount': 0,
      'urgent': [],
      'today': [],
      'maintenance': [],
    });
    expect(data.progress, .375);
  });

  for (final size in [const Size(390, 844), const Size(320, 640)]) {
    testWidgets(
      'field dashboard handles failure, retry and navigation at $size',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.reset);
        final client = ControlledClient(
          (request) async => request.path == '/api/auth/logout'
              ? null
              : sessionJson(role: 'FIELD_PERSONNEL'),
        );
        final dashboard = DashboardFixture();
        await tester.pumpWidget(
          ElevoraApp(
            repository: MobileAuthRepository(
              AuthApi(client),
              MemorySecureStore(),
              backendOrigin: client.baseUrl,
            ),
            dashboardRepository: dashboard,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AppShell), findsNothing);
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.first, 'hesap@example.test');
        await tester.enterText(fields.last, 'input-only');
        final login = find.widgetWithText(ElevatedButton, 'Giriş Yap');
        await tester.ensureVisible(login);
        await tester.tap(login);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.bySemanticsLabel('Görevler yükleniyor'), findsOneWidget);
        expect(find.text('Merhaba, Deneme Hesabı'), findsOneWidget);
        expect(find.text('Saha Personeli • Deneme Şirketi'), findsOneWidget);

        dashboard.first.completeError(AuthFailure.connection);
        await tester.pumpAndSettle();
        expect(find.textContaining('Sunucuya bağlanılamadı'), findsOneWidget);
        await tester.tap(find.text('Tekrar Dene'));
        await tester.pumpAndSettle();
        expect(find.text('%0'), findsOneWidget);
        expect(find.byTooltip('Bildirimler (2 okunmamış)'), findsOneWidget);
        for (final tab in AppTab.values) {
          expect(
            find.descendant(
              of: find.byType(AppShell),
              matching: find.text(tab.label),
            ),
            findsAtLeastNWidgets(1),
          );
        }

        final scroll = find.byType(Scrollable).last;
        await tester.drag(scroll, const Offset(0, 260));
        await tester.pumpAndSettle();
        expect(dashboard.calls, 3);
        await tester.scrollUntilVisible(
          find.text('Yaklaşan bakım bulunmuyor.'),
          150,
          scrollable: scroll,
        );
        expect(find.text('Bugün için görev bulunmuyor.'), findsOneWidget);
        expect(find.text('Ayarlar'), findsOneWidget);
        expect(find.byTooltip('Bildirimler (2 okunmamış)'), findsOneWidget);
        await tester.tap(find.text('Takvim'));
        await tester.pumpAndSettle();
        expect(find.text('Bu ekran geliştirme aşamasında.'), findsOneWidget);
        await tester.tap(find.text('Ayarlar'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Çıkış yap'));
        await tester.pumpAndSettle();
        expect(client.requests.last.path, '/api/auth/logout');
        expect(find.byType(AppShell), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
