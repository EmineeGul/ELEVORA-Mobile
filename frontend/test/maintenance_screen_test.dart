import 'package:elevora_mobile/models/task_detail.dart';
import 'dart:async';
import 'package:elevora_mobile/repositories/task_detail_repository.dart';
import 'package:elevora_mobile/widgets/task_operation_widgets.dart';
import 'attachments_test.dart' show FakeFiles;
import 'material_management_test.dart' show FakeMaterials;

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/models/maintenance_operation.dart';
import 'package:elevora_mobile/providers/maintenance_provider.dart';
import 'package:elevora_mobile/repositories/maintenance_repository.dart';
import 'package:elevora_mobile/screens/tasks/maintenance_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _requiredItem = 20;

class _Repository implements MaintenanceRepository {
  _Repository({this.empty = false});
  final bool empty;
  final pending = Completer<MaintenanceOperation>();
  int? openedTask;
  bool failSave = false;

  MaintenanceOperation operation({Map<String, dynamic>? saved}) =>
      MaintenanceOperation.fromJson({
        'task': {
          'task': {
            'id': 4,
            'title': 'Periyodik bakım',
            'number': 'PDD-011-TEST',
            'type': 'bakim',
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
        'startedAt': '2026-12-14T06:00:00Z',
        'editable': true,
        'draft':
            saved ??
            {'version': 0, 'answers': [], 'operations': [], 'followUp': false},
        'categories': [
          if (!empty)
            {
              'id': 2,
              'title': 'Mekanik kontroller',
              'items': [
                {
                  'id': _requiredItem,
                  'title': 'Kapı kontrolü',
                  'required': true,
                  'allowsNotApplicable': true,
                },
              ],
            },
        ],
        'photos': [],
        'materials': [],
      });

  @override
  Future<MaintenanceOperation> openMaintenance(int id) async {
    openedTask = id;
    return pending.future;
  }

  @override
  Future<MaintenanceOperation> saveMaintenance(
    int id,
    Map<String, Object> draft,
  ) async {
    if (failSave) throw AuthFailure.connection;
    return operation(saved: {...draft, 'version': 1});
  }

  @override
  Future<List<String>> maintenanceReadiness(int id) async => [];
}

class _WithResources extends _Repository implements TaskResources {
  @override
  FakeFiles attachments(int task) => FakeFiles();
  @override
  FakeMaterials materials(int task) => FakeMaterials();
}

class _Workflow extends _Repository implements TaskWorkflow {
  List<String> issues = [];
  @override
  Future<List<String>> maintenanceReadiness(int id) async => issues;
  int? submittedVersion;
  @override
  Future<TaskDetail> transition(int id, String action, {int? version}) async {
    expect(action, 'submit');
    submittedVersion = version;
    throw AuthFailure.timeout;
  }
}

void main() {
  testWidgets(
    'direct finish validates, allows cancellation and reports no false success',
    (tester) async {
      final repo = _Workflow()..issues = ['Kapı kontrolü eksik'];
      repo.pending.complete(repo.operation());
      await tester.pumpWidget(
        MaterialApp(
          home: MaintenanceScreen(
            taskId: 4,
            repository: repo,
            unread: 0,
            finishOnOpen: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Kapı kontrolü eksik'), findsOneWidget);
      expect(find.text('Onaya Gönder'), findsNothing);
      await tester.tap(find.text('Forma Dön'));
      await tester.pumpAndSettle();
      repo.issues = [];
      for (final choice in ['Vazgeç', 'Onaya Gönder']) {
        final finish = find.text('Görevi Bitir');
        await tester.ensureVisible(finish);
        await tester.tap(finish);
        await tester.pumpAndSettle();
        expect(find.text('Görevi Bitir ve Onaya Gönder'), findsOneWidget);
        await tester.tap(find.text(choice));
        await tester.pumpAndSettle();
        expect(repo.submittedVersion, choice == 'Vazgeç' ? null : 0);
        expect(find.text('Görev yönetici onayına gönderildi.'), findsNothing);
      }
    },
  );
  test(
    'submission checks the saved version and reloads after a timeout',
    () async {
      final repository = _Workflow();
      final form = MaintenanceProvider(4, repository);
      repository.pending.complete(repository.operation());
      await form.load();
      form.setField('notes', 'Kontrol edildi');
      repository.failSave = true;
      expect(await form.submit(), isFalse);
      expect(repository.submittedVersion, isNull);
      expect(form.dirty, isTrue);
      repository.failSave = false;
      expect(await form.verify(), isEmpty);
      repository.openedTask = null;
      expect(await form.submit(), isFalse);
      expect(repository.submittedVersion, 1);
      expect(repository.openedTask, 4);
      form.dispose();
    },
  );

  testWidgets(
    'stopped clock displays server time and cancels the active timer',
    (tester) async {
      Widget clock(bool running) => MaterialApp(
        home: TaskElapsedTime(
          startedAt: DateTime.utc(2001),
          milliseconds: 3723000,
          running: running,
        ),
      );
      await tester.pumpWidget(clock(true));
      await tester.pumpWidget(clock(false));
      await tester.pump(const Duration(hours: 3));
      expect(find.text('01:02:03'), findsOneWidget);
    },
  );

  testWidgets(
    'Dosya ve malzeme ekranları Maintenance taslağını ve başlangıcını korur',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 4200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = _WithResources();
      repo.pending.complete(repo.operation());
      await tester.pumpWidget(
        MaterialApp(
          home: MaintenanceScreen(taskId: 4, repository: repo, unread: 0),
        ),
      );
      await tester.pumpAndSettle();
      final start = tester
          .widget<TaskElapsedTime>(find.byType(TaskElapsedTime))
          .startedAt;
      final notes = find.widgetWithText(TextFormField, 'Açıklamalar');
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
    'valid exemption, critical resolution, save retry and rehydration',
    () async {
      final repository = _Repository();
      final form = MaintenanceProvider(4, repository);
      addTearDown(form.dispose);
      repository.pending.complete(repository.operation());
      await form.load();
      expect(form.loading, isFalse);
      form.setAnswer(_requiredItem, 'result', 'NOT_APPLICABLE');
      expect(form.counted(form.items.single), isFalse);
      form.setAnswer(_requiredItem, 'explanation', 'Bu ekipmanda özellik yok.');
      form.setField('assessment', 'SUITABLE');
      expect(form.canVerify, isTrue);

      form.setAnswer(_requiredItem, 'result', 'NONCONFORMING');
      expect(form.fields['assessment'], isNull);
      form.setAnswer(_requiredItem, 'severity', 'CRITICAL');
      form.setAnswer(_requiredItem, 'explanation', 'Saha bulgusu');
      form.setAnswer(_requiredItem, 'intervention', 'TEMPORARY');
      expect(form.allowedAssessments, {'UNSAFE'});
      form.setAnswer(_requiredItem, 'intervention', 'RESOLVED');
      form.setAnswer(_requiredItem, 'resolution', 'Yapılan müdahale');
      form.setAnswer(_requiredItem, 'retested', true);
      expect(form.allowedAssessments, contains('SUITABLE'));
      form.setField('assessment', 'SUITABLE');
      expect(form.canVerify, isTrue);

      repository.failSave = true;
      expect(await form.save(), isFalse);
      expect(form.error, AuthFailure.connection.message);
      expect(form.dirty, isTrue);
      repository.failSave = false;
      expect(await form.save(), isTrue);
      expect(form.answers[_requiredItem]?['resolution'], 'Yapılan müdahale');
      expect(form.fields['version'], 1);
      expect(form.dirty, isFalse);
    },
  );

  test('empty checklist still requires the maintenance assessment', () async {
    final repo = _Repository(empty: true);
    final form = MaintenanceProvider(4, repo);
    addTearDown(form.dispose);
    repo.pending.complete(repo.operation());
    await form.load();
    expect(form.readinessIssues, ['Genel bakım değerlendirmesi seçilmeli.']);
    form.setField('assessment', 'SUITABLE');
    expect(form.canVerify, isTrue);
  });

  testWidgets('unassigned list, loading, selected tab and save before exit', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _Repository(empty: true);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => MaintenanceScreen(
                    taskId: 4,
                    repository: repository,
                    unread: 0,
                  ),
                ),
              ),
              child: const Text('Aç'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Aç'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repository.pending.complete(repository.operation());
    await tester.pumpAndSettle();
    expect(repository.openedTask, 4);
    expect(find.text('Görevler'), findsOneWidget);
    expect(
      find.text('Bu bakım görevine henüz kontrol listesi atanmamıştır.'),
      findsOneWidget,
    );
    final summary = find.widgetWithText(FilledButton, 'İşlem Özetine Geç');
    expect(tester.widget<FilledButton>(summary).onPressed, isNull);
    final notes = find.widgetWithText(TextFormField, 'Açıklamalar');
    await tester.ensureVisible(notes);
    await tester.enterText(notes, 'Taslak notu');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Kaydedilmemiş Değişiklikler'), findsOneWidget);
    repository.failSave = true;
    await tester.tap(find.text('Kaydet ve Çık'));
    await tester.pumpAndSettle();
    expect(find.text('Bakım İşlemi'), findsOneWidget);
    repository.failSave = false;
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet ve Çık'));
    await tester.pumpAndSettle();
    expect(find.text('Aç'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('category, result inputs and issue summary update on the form', (
    tester,
  ) async {
    final repository = _Repository();
    repository.pending.complete(repository.operation());
    await tester.pumpWidget(
      MaterialApp(
        home: MaintenanceScreen(taskId: 4, repository: repository, unread: 0),
      ),
    );
    await tester.pumpAndSettle();
    final category = find.text('Mekanik kontroller');
    await tester.ensureVisible(category);
    await tester.tap(category);
    await tester.pumpAndSettle();
    final result = find.byType(DropdownButton<String>).first;
    await tester.ensureVisible(result);
    await tester.tap(result);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uygulanamaz').last);
    await tester.pumpAndSettle();
    final reason = find.widgetWithText(
      TextFormField,
      'Uygulanamaz gerekçesi • Zorunlu',
    );
    expect(reason, findsOneWidget);
    await tester.ensureVisible(reason);
    await tester.enterText(reason, 'Özellik bulunmuyor');
    await tester.pump();
    expect(find.text('1/1'), findsOneWidget);
    await tester.ensureVisible(result);
    await tester.tap(result);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Uygunsuz').last);
    await tester.pumpAndSettle();
    final issue = find.widgetWithText(TextFormField, 'Tespit edilen sorun');
    await tester.ensureVisible(issue);
    await tester.enterText(issue, 'Kapı sorunu');
    await tester.pump();
    expect(find.textContaining('Kapı sorunu ·'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('backend load error is shown', (tester) async {
    final repository = _Repository();
    await tester.pumpWidget(
      MaterialApp(
        home: MaintenanceScreen(taskId: 4, repository: repository, unread: 0),
      ),
    );
    repository.pending.completeError(AuthFailure.forbidden);
    await tester.pumpAndSettle();
    expect(find.text(AuthFailure.forbidden.message), findsOneWidget);
    expect(find.text('Tekrar Dene'), findsOneWidget);
  });
}
