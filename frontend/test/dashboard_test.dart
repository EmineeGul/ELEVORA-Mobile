import 'dart:async';

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/main.dart';
import 'package:elevora_mobile/models/dashboard_summary.dart';
import 'package:elevora_mobile/models/task_detail.dart';
import 'package:elevora_mobile/models/task_list.dart';
import 'package:elevora_mobile/repositories/auth_repository.dart';
import 'package:elevora_mobile/repositories/dashboard_repository.dart';
import 'package:elevora_mobile/repositories/task_repository.dart';
import 'package:elevora_mobile/repositories/task_detail_repository.dart';
import 'package:elevora_mobile/services/auth_api.dart';
import 'package:elevora_mobile/widgets/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test_fixtures.dart';

class DashboardFixture implements DashboardRepository {
  DashboardFixture({this.following});
  int calls = 0;
  final first = Completer<DashboardSummary>();
  final DashboardSummary? following;

  @override
  Future<DashboardSummary> summary() =>
      ++calls == 1 ? first.future : Future.value(following ?? empty);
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

class _TaskFixture implements TaskRepository {
  final queries = <Map<String, String>>[];

  @override
  Future<List<int>> customers(String search) async => [];

  @override
  Future<TaskPage> list(Map<String, String> query) async {
    queries.add(query);
    final fromSummary = query['status'] == 'dashboardPending';
    return TaskPage.fromJson({
      'items': [
        if (fromSummary)
          {
            'id': 1,
            'number': 'TEST-1',
            'title': 'İlk hesabın görevi',
            'type': 'bakim',
            'status': 'atandi',
            'priority': 'orta',
            'overdue': false,
          },
      ],
      'total': fromSummary ? 1 : 0,
      'page': 0,
      'hasNext': false,
      'counts': {
        'all': fromSummary ? 1 : 0,
        'pending': fromSummary ? 1 : 0,
        'inProgress': 0,
        'approval': 0,
        'completed': 0,
      },
      'unread': 2,
      'companyDate': '2026-12-13',
    });
  }
}

class _DetailFixture implements TaskDetailRepository {
  final loaded = <int>[];
  final started = <int>[];

  @override
  Future<TaskDetail> detail(int id) async {
    loaded.add(id);
    return _result(id);
  }

  TaskDetail _result(int id) {
    return TaskDetail.fromJson({
      'task': {
        'id': id,
        'title': 'Görevin gerçek detayı',
        'number': 'TEST-$id',
        'type': 'bakim',
        'status': started.contains(id) ? 'devam_ediyor' : 'atandi',
        'priority': 'orta',
        'overdue': false,
      },
      'planning': <String, dynamic>{},
      'history': {'items': [], 'page': 0, 'hasNext': false},
      'checklist': [],
      'action': started.contains(id) ? 'CONTINUE' : 'START',
      'unread': 3,
    });
  }

  @override
  Future<TaskDetail> start(int id) async {
    started.add(id);
    return _result(id);
  }

  @override
  Future<TaskHistoryPage> history(int id, int page) =>
      throw UnsupportedError('Fixture has one page');
}

void main() {
  testWidgets(
    'home task starts in detail and refreshes the original home tab',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final dashboard = DashboardFixture(
        following: DashboardSummary(
          date: empty.date,
          total: 1,
          pending: 0,
          inProgress: 1,
          completed: 0,
          unread: 2,
          urgentCount: 0,
          urgent: [],
          today: [],
          maintenance: [],
        ),
      );
      final detail = _DetailFixture();
      final client = ControlledClient(
        (_) async => sessionJson(role: 'FIELD_PERSONNEL'),
      );
      dashboard.first.complete(
        DashboardSummary(
          date: empty.date,
          total: 1,
          pending: 1,
          inProgress: 0,
          completed: 0,
          unread: 2,
          urgentCount: 1,
          urgent: [
            const DashboardTask(
              42,
              'TEST-42',
              'Öncelikli bakım kaydı',
              'bakim',
              'atandi',
              'kritik',
              null,
              null,
              null,
              null,
            ),
          ],
          today: [],
          maintenance: [],
        ),
      );
      await tester.pumpWidget(
        ElevoraApp(
          repository: MobileAuthRepository(
            AuthApi(client),
            MemorySecureStore(),
            backendOrigin: client.baseUrl,
          ),
          dashboardRepository: dashboard,
          taskRepository: _TaskFixture(),
          taskDetailRepository: detail,
        ),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'hesap@example.test');
      await tester.enterText(fields.last, 'input-only');
      final login = find.widgetWithText(ElevatedButton, 'Giriş Yap');
      await tester.ensureVisible(login);
      await tester.tap(login);
      await tester.pumpAndSettle();
      final card = find.text('Öncelikli bakım kaydı');
      await tester.scrollUntilVisible(
        card,
        180,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(detail.loaded, [42]);
      expect(tester.widget<AppShell>(find.byType(AppShell)).tab, AppTab.tasks);
      await tester.tap(find.text('Görevi Başlat'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Görevi Başlat').last);
      await tester.pumpAndSettle();
      expect(detail.started, [42]);
      expect(find.text('Göreve Devam Et'), findsOneWidget);
      expect(dashboard.calls, 2);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(tester.widget<AppShell>(find.byType(AppShell)).tab, AppTab.home);
    },
  );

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
        final client = ControlledClient((request) async {
          if (request.path == '/api/auth/logout') return null;
          if (request.path == '/api/auth/me') return profileJson('FIELD_PERSONNEL');
          final session = sessionJson(role: 'FIELD_PERSONNEL');
          if (request.json?['email'] != 'ikinci@example.test') return session;
          return {
            ...session,
            'user': {
              ...profileJson('FIELD_PERSONNEL'),
              'userId': 11,
              'email': 'ikinci@example.test',
              'firstName': 'İkinci',
            },
          };
        });
        final dashboard = DashboardFixture();
        final tasks = _TaskFixture();
        final detail = _DetailFixture();
        await tester.pumpWidget(
          ElevoraApp(
            repository: MobileAuthRepository(
              AuthApi(client),
              MemorySecureStore(),
              backendOrigin: client.baseUrl,
            ),
            dashboardRepository: dashboard,
            taskRepository: tasks,
            taskDetailRepository: detail,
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
          find.text('Yaklaşan görev bulunmuyor.'),
          150,
          scrollable: scroll,
        );
        expect(find.text('Bugün için görev bulunmuyor.'), findsOneWidget);
        expect(find.text('Ayarlar'), findsOneWidget);
        expect(find.byTooltip('Bildirimler (2 okunmamış)'), findsOneWidget);
        await tester.tap(find.text('Takvim'));
        await tester.pumpAndSettle();
        expect(find.text('Takvim ve Bakım Planları'), findsOneWidget);
        await tester.tap(find.text('Ana Sayfa'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Bekleyen'),
          -150,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text('Bekleyen'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<AppShell>(find.byType(AppShell)).tab,
          AppTab.tasks,
        );
        expect(
          tasks.queries.single,
          containsPair('status', 'dashboardPending'),
        );
        expect(tasks.queries.single, containsPair('range', 'dashboardSummary'));
        expect(tasks.queries.single, containsPair('dashboardToday', 'true'));
        expect(find.text('Ana sayfa • Bekleyen'), findsOneWidget);
        expect(find.text('İlk hesabın görevi'), findsOneWidget);
        await tester.ensureVisible(find.text('İlk hesabın görevi'));
        await tester.tap(find.text('İlk hesabın görevi'));
        await tester.pumpAndSettle();
        expect(detail.loaded, [1]);
        expect(find.text('Görevin gerçek detayı'), findsOneWidget);
        expect(find.byTooltip('Bildirimler (3 okunmamış)'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text('Ana sayfa • Bekleyen'), findsOneWidget);
        await tester.tap(find.text('Takvim'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Görevler'));
        await tester.pumpAndSettle();
        expect(tasks.queries, hasLength(1));
        expect(find.text('Ana sayfa • Bekleyen'), findsOneWidget);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(find.text('Ana sayfa • Bekleyen'), findsOneWidget);
        expect(tasks.queries, hasLength(1));
        expect(
          client.requests.where((request) => request.path == '/api/auth/login'),
          hasLength(1),
        );
        await tester.tap(find.text('Ayarlar'));
        await tester.pumpAndSettle();
        final logout = find.text('Çıkış Yap');
        await tester.scrollUntilVisible(logout, 200, scrollable: find.byType(Scrollable).last);
        await Scrollable.ensureVisible(tester.element(logout), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(logout);
        await tester.pumpAndSettle();
        await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: logout));
        await tester.pumpAndSettle();
        expect(client.requests.last.path, '/api/auth/logout');
        expect(find.byType(AppShell), findsNothing);
        expect(find.text('Hoş Geldiniz'), findsOneWidget);
        final loginFields = find.byType(TextFormField);
        await tester.enterText(loginFields.first, 'ikinci@example.test');
        await tester.enterText(loginFields.last, 'input-only');
        await tester.ensureVisible(login);
        await tester.tap(login);
        await tester.pumpAndSettle();
        expect(find.text('Merhaba, İkinci Hesabı'), findsOneWidget);
        expect(find.text('Merhaba, Deneme Hesabı'), findsNothing);
        await tester.tap(find.text('Görevler'));
        await tester.pumpAndSettle();
        expect(tasks.queries, hasLength(2));
        expect(tasks.queries.last['status'], isNull);
        expect(tasks.queries.last['range'], isNull);
        expect(find.text('Ana sayfa • Bekleyen'), findsNothing);
        expect(find.text('İlk hesabın görevi'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
