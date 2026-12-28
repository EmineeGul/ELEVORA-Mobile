import 'dart:async';
import 'package:elevora_mobile/models/task_detail.dart';
import 'package:elevora_mobile/repositories/task_detail_repository.dart';
import 'package:elevora_mobile/widgets/task_operation_widgets.dart';
import 'attachments_test.dart' show FakeFiles;
import 'material_management_test.dart' show FakeMaterials;

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/models/fault_service_operation.dart';
import 'package:elevora_mobile/providers/fault_service_provider.dart';
import 'package:elevora_mobile/repositories/fault_service_repository.dart';
import 'package:elevora_mobile/screens/tasks/fault_service_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements FaultServiceRepository {
  _Repository({this.service = false, this.safety = true});
  final bool service;
  final bool? safety;
  final pending = Completer<FaultServiceOperation>();
  int? opened;
  AuthFailure? failure;
  bool submitted = false;

  FaultServiceOperation response([Map<String, Object?>? draft]) =>
      FaultServiceOperation.fromJson({
        'task': {
          'task': {
            'id': 12,
            'title': 'Yerel saha görevi',
            'number': 'PDD-012-TEST',
            'type': service ? 'kontrol' : 'ariza',
            'status': submitted ? 'onay_bekliyor' : 'devam_ediyor',
            'priority': 'kritik',
            'overdue': false,
          },
          'planning': {'startedAt': '2026-12-14T09:00:00'},
          'checklist': [],
          'history': {'items': [], 'hasNext': false, 'page': 0},
          'action': submitted ? 'REPORT' : 'CONTINUE',
          'unread': 0,
        },
        'editable': !submitted,
        'startedAt': '2026-12-14T06:00:00Z',
        'report': {'description': 'Kayıtlı servis talebi'},
        'draft': draft ?? {'version': 0, 'checks': [], 'operations': []},
        'categories': [
          {
            'id': 2,
            'title': 'Son kontroller',
            'items': [
              {
                'id': 8,
                'title': 'Kontrol maddesi',
                'required': true,
                'allowsNotApplicable': true,
                'safetyControl': safety,
              },
            ],
          },
        ],
        'photos': [],
        'materials': [],
      });

  @override
  Future<FaultServiceOperation> openFaultService(int id) {
    opened = id;
    return pending.future;
  }

  @override
  Future<FaultServiceOperation> saveFaultService(
    int id,
    Map<String, Object?> draft,
  ) async {
    if (failure != null) throw failure!;
    return response({...draft, 'version': 1});
  }

  @override
  Future<List<String>> faultServiceReadiness(int id) async => [];
}

class _WithResources extends _Repository implements TaskResources {
  @override
  FakeFiles attachments(int task) => FakeFiles();
  @override
  FakeMaterials materials(int task) => FakeMaterials();
}

class _SubmissionRepository extends _Repository implements TaskWorkflow {
  _SubmissionRepository({required super.service});
  int submissions = 0;
  final confirmed = Completer<void>();

  @override
  Future<TaskDetail> transition(int id, String action, {int? version}) async {
    expect(action, 'submit');
    expect(version, 0);
    submissions++;
    await confirmed.future;
    submitted = true;
    return response().task;
  }
}

void main() {
  for (final service in [true, false]) {
    testWidgets(
      'direct finish waits for server approval-pending state, service=$service',
      (tester) async {
        final repo = _SubmissionRepository(service: service);
        repo.pending.complete(repo.response());
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<Object>(
                      builder: (_) => FaultServiceScreen(
                        taskId: 12,
                        repository: repo,
                        unread: 0,
                        service: service,
                        finishOnOpen: true,
                      ),
                    ),
                  ),
                  child: const Text('Detay'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Detay'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Onaya Gönder'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(repo.submissions, 1);
        expect(find.text('Görev yönetici onayına gönderildi.'), findsNothing);
        repo.confirmed.complete();
        await tester.pumpAndSettle();
        expect(find.text('Detay'), findsOneWidget);
        expect(find.text('Görev yönetici onayına gönderildi.'), findsOneWidget);
        expect(repo.submissions, 1);
      },
    );
  }
  testWidgets(
    'Dosya ve malzeme ekranları FaultService taslağını ve başlangıcını korur',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 4200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = _WithResources();
      repo.pending.complete(repo.response());
      await tester.pumpWidget(
        MaterialApp(
          home: FaultServiceScreen(
            taskId: 12,
            repository: repo,
            unread: 0,
            service: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final start = tester
          .widget<TaskElapsedTime>(find.byType(TaskElapsedTime))
          .startedAt;
      final notes = find.widgetWithText(TextFormField, 'Ek gözlemler');
      await tester.ensureVisible(notes);
      await tester.enterText(notes, 'Korunan not');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      for (final label in ['Fotoğraf ve Belgeler', 'Malzeme ve Parçalar']) {
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kaydet ve Göreve Dön'));
        await tester.pumpAndSettle();
        expect(find.text('Korunan not'), findsOneWidget);
        expect(
          tester
              .widget<TaskElapsedTime>(find.byType(TaskElapsedTime))
              .startedAt,
          start,
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  test(
    'unperformed safety check requires reasons and prevents reopening',
    () async {
      final repo = _Repository();
      final provider = FaultServiceProvider(12, repo);
      addTearDown(provider.dispose);
      repo.pending.complete(repo.response());
      await provider.load();
      provider.change('entrapment', 'NONE');
      provider.change('outcome', 'FIXED');
      provider.changeCheck(8, 'result', 'PASSED');
      expect(provider.recommendations, contains('REOPEN'));
      provider.change('recommendation', 'REOPEN');
      provider.changeCheck(8, 'result', 'NOT_PERFORMED');
      expect(provider.recommendations, isNot(contains('REOPEN')));
      expect(provider.fields['recommendation'], isNull);
      expect(provider.recorded(provider.items.single), isFalse);
      provider.changeCheck(
        8,
        'explanation',
        'Güvenli test koşulu oluşturulamadı.',
      );
      expect(provider.recorded(provider.items.single), isTrue);
      expect(provider.needsFollowUp, isTrue);
      repo.failure = AuthFailure.connection;
      expect(await provider.save(), isFalse);
      expect(provider.dirty, isTrue);
      expect(
        provider.checks[8]?['explanation'],
        'Güvenli test koşulu oluşturulamadı.',
      );
      repo.failure = null;
      expect(await provider.save(), isTrue);
      expect(provider.fields['version'], 1);
      provider.change('notes', 'Yeni not');
      repo.failure = AuthFailure.conflict;
      expect(await provider.save(), isFalse);
      repo.failure = null;
      expect(await provider.save(), isFalse);
      expect(provider.dirty, isTrue);
    },
  );

  test(
    'unclassified checks block release and unresolved critical checks require keeping out',
    () async {
      final repo = _Repository(service: true, safety: null);
      final provider = FaultServiceProvider(12, repo);
      addTearDown(provider.dispose);
      repo.pending.complete(repo.response());
      await provider.load();
      provider.change('faultFound', false);
      provider.change('serviceEvaluation', 'Arıza bulunmadı.');
      provider.change('outcome', 'SERVICE_COMPLETED');
      provider.change('entrapment', 'NONE');
      provider.changeCheck(8, 'result', 'PASSED');
      expect(provider.stages['Teşhis veya servis değerlendirmesi'], isTrue);
      expect(provider.recommendations, isNot(contains('REOPEN')));
      provider.changeCheck(8, 'result', 'FAILED');
      provider.changeCheck(8, 'severity', 'CRITICAL');
      expect(provider.recommendations, {'KEEP_OUT'});
    },
  );

  testWidgets(
    'service screen shows real task and request without requiring fault fields',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = _Repository(service: true);
      await tester.pumpWidget(
        MaterialApp(
          home: FaultServiceScreen(
            taskId: 12,
            repository: repo,
            unread: 0,
            service: true,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      repo.pending.complete(repo.response());
      await tester.pumpAndSettle();
      expect(repo.opened, 12);
      expect(find.text('Servis Kontrolü'), findsOneWidget);
      expect(find.text('PDD-012-TEST'), findsOneWidget);
      expect(find.text('Görevler'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Kayıtlı servis talebi'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Kayıtlı servis talebi'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Arıza tespit edildi mi?'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Arıza kategorisi'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
