import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/main.dart';
import 'package:elevora_mobile/repositories/auth_repository.dart';
import 'package:elevora_mobile/repositories/task_detail_repository.dart';
import 'package:elevora_mobile/repositories/task_repository.dart';
import 'package:elevora_mobile/services/auth_api.dart';
import 'package:elevora_mobile/services/task_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test_fixtures.dart';

void main() {
  for (final (type, screen) in [
    ('ariza', 'Arıza ve Servis İşlemi'),
    ('kontrol', 'Servis Kontrolü'),
  ]) {
    testWidgets('admin starts and resumes their assigned $type task', (
      tester,
    ) async {
      final row = <String, Object?>{
        'id': 12,
        'title': 'Yöneticiye atanmış görev',
        'number': 'Y-12',
        'type': type,
        'status': 'atandi',
        'priority': 'orta',
        'overdue': false,
      };
      final detail = <String, Object?>{
        'task': row,
        'planning': <String, Object?>{},
        'checklist': [],
        'history': {'items': [], 'hasNext': false, 'page': 0},
        'action': 'START',
        'unread': 0,
      };
      final client = ControlledClient((request) async {
        switch (request.path) {
          case '/api/auth/login':
            return sessionJson();
          case '/api/tasks/field-operations':
            return {
              'items': [row],
              'total': 1,
              'page': 0,
              'hasNext': false,
              'counts': {'all': 1},
              'unread': 0,
              'companyDate': '2026-12-14',
            };
          case '/api/tasks/field-operations/12':
            return detail;
          case '/api/tasks/field-operations/12/start':
            row['status'] = 'devam_ediyor';
            detail['action'] = 'CONTINUE';
            detail['planning'] = {'startedAt': '2026-12-14T09:00:00'};
            return detail;
          case '/api/tasks/12/fault-service':
            return {
              'task': detail,
              'startedAt': '2026-12-14T06:00:00Z',
              'editable': true,
              'report': {'description': 'Gerçek görev açıklaması'},
              'draft': {'version': 0, 'checks': [], 'operations': []},
              'categories': [],
              'materials': [],
              'photos': [],
            };
          default:
            return AuthFailure.forbidden;
        }
      });
      final auth = MobileAuthRepository(
        AuthApi(client),
        MemorySecureStore(),
        backendOrigin: client.baseUrl,
      );
      final api = TaskApi(client);
      await tester.pumpWidget(
        ElevoraApp(
          repository: auth,
          taskRepository: MobileTaskRepository(api, auth),
          taskDetailRepository: MobileTaskDetailRepository(
            api,
            auth,
            adminFieldOperations: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'hesap@example.test');
      await tester.enterText(fields.last, 'örnek şifre');
      final login = find.widgetWithText(ElevatedButton, 'Giriş Yap');
      await tester.ensureVisible(login);
      await tester.tap(login);
      await tester.pumpAndSettle();
      expect(find.text('Oturum doğrulandı'), findsOneWidget);
      await tester.tap(find.text('Atanmış arıza ve servis görevlerim'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yöneticiye atanmış görev'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Görevi Başlat'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Görevi Başlat').last);
      await tester.pumpAndSettle();
      expect(find.text(screen), findsOneWidget);
      expect(find.text('Görevler'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Göreve Devam Et'));
      await tester.pumpAndSettle();
      expect(find.text(screen), findsOneWidget);
      expect(
        client.requests.where(
          (request) => request.path == '/api/tasks/field-operations/12/start',
        ),
        hasLength(1),
      );
      expect(
        client.requests.where(
          (request) => request.path == '/api/tasks/12/fault-service',
        ),
        hasLength(2),
      );
      expect(
        client.requests.any((request) => request.path == '/api/tasks'),
        isFalse,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
