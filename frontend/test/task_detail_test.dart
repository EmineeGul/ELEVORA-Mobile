import 'dart:async';

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/models/task_detail.dart';
import 'package:elevora_mobile/providers/task_detail_provider.dart';
import 'package:elevora_mobile/repositories/task_detail_repository.dart';
import 'package:elevora_mobile/screens/tasks/task_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

TaskDetail fixture(
  String action,
  String status, {
  bool running = false,
  bool paused = false,
}) => TaskDetail.fromJson({
  'workTime': {'running': running, 'paused': paused, 'milliseconds': 4000},
  'task': {
    'id': 1,
    'title': 'Bakım görevi',
    'number': 'GRV-1',
    'description': 'Gerçek açıklama',
    'type': 'bakim',
    'status': status,
    'priority': 'kritik',
    'overdue': false,
    'progress': {'answered': 1, 'total': 2},
  },
  'technician': 'Test Teknisyen',
  'planning': <String, dynamic>{},
  'checklist': ['Kapı'],
  'history': {'items': [], 'hasNext': false, 'page': 0},
  'action': action,
  'unread': 2,
});

class _Repository implements TaskDetailRepository {
  int starts = 0;
  int reads = 0;
  final reply = Completer<TaskDetail>();
  TaskDetail current = fixture('START', 'atandi');

  @override
  Future<TaskDetail> detail(int id) async {
    reads++;
    return current;
  }

  @override
  Future<TaskDetail> start(int id) {
    starts++;
    return reply.future;
  }

  @override
  Future<TaskHistoryPage> history(int id, int page) async =>
      TaskHistoryPage.fromJson({'items': [], 'hasNext': false, 'page': page});
}

void main() {
  testWidgets('active, paused and submitted actions follow server state', (
    tester,
  ) async {
    final repo = _Repository()
      ..current = fixture('CONTINUE', 'devam_ediyor', running: true);
    final provider = TaskDetailProvider(1, repo, () {});
    addTearDown(provider.dispose);
    await provider.load();
    var finishes = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskDetailScreen(
            provider: provider,
            onAction: (_) {},
            onReference: (_, _) {},
            onFinish: (_) => finishes++,
          ),
        ),
      ),
    );
    expect(find.text('Ara Ver'), findsOneWidget);
    await tester.tap(find.text('Görevi Bitir'));
    expect(finishes, 1);
    repo.current = fixture('CONTINUE', 'devam_ediyor', paused: true);
    await provider.load();
    await tester.pumpAndSettle();
    expect(find.text('Ara Ver'), findsNothing);
    expect(find.text('Göreve Devam Et'), findsOneWidget);
    repo.current = fixture('REPORT', 'onay_bekliyor');
    await provider.load();
    await tester.pumpAndSettle();
    expect(find.text('Yönetici Onayı Bekleniyor'), findsOneWidget);
    for (final label in ['Göreve Devam Et', 'Ara Ver', 'Görevi Bitir']) {
      expect(find.text(label), findsNothing);
    }
  });
  test(
    'a lost start response is reconciled with the server without a second write',
    () async {
      final repository = _Repository();
      var updates = 0;
      final provider = TaskDetailProvider(1, repository, () => updates++);
      addTearDown(provider.dispose);
      await provider.load();
      final start = provider.start();
      repository.current = fixture('CONTINUE', 'devam_ediyor');
      repository.reply.completeError(AuthFailure.timeout);
      await start;
      expect(provider.data?.action, TaskAction.resume);
      expect(provider.startFailure, isNull);
      expect(repository.reads, 2);
      expect(repository.starts, 1);
      expect(updates, 1);
    },
  );

  testWidgets(
    'confirmation can be cancelled and a pending start prevents duplicate posts',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = _Repository();
      final provider = TaskDetailProvider(1, repository, () {});
      addTearDown(provider.dispose);
      await provider.load();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskDetailScreen(
              provider: provider,
              onAction: (_) {},
              onReference: (_, _) {},
            ),
          ),
        ),
      );
      expect(find.text('Görev İlerlemesi • %50'), findsOneWidget);
      await tester.tap(find.text('Görevi Başlat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(repository.starts, 0);
      await tester.tap(find.text('Görevi Başlat'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Görevi Başlat').last);
      await tester.pump();
      expect(find.text('Görev başlatılıyor'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Görev başlatılıyor'),
            )
            .onPressed,
        isNull,
      );
      repository.reply.complete(fixture('CONTINUE', 'devam_ediyor'));
      await tester.pumpAndSettle();
      expect(find.text('Göreve Devam Et'), findsOneWidget);
      expect(find.text('Devam Ediyor'), findsOneWidget);
      expect(repository.starts, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('cancelled task has no main action', (tester) async {
    final repository = _Repository()..current = fixture('NONE', 'iptal_edildi');
    final provider = TaskDetailProvider(1, repository, () {});
    addTearDown(provider.dispose);
    await provider.load();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskDetailScreen(
            provider: provider,
            onAction: (_) {},
            onReference: (_, _) {},
          ),
        ),
      ),
    );
    expect(find.byType(FilledButton), findsNothing);
    expect(find.text('İptal Edildi'), findsOneWidget);
  });
}
