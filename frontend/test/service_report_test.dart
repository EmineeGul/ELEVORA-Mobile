import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/models/service_report.dart';
import 'package:elevora_mobile/models/task_detail.dart';
import 'package:elevora_mobile/providers/report_provider.dart';
import 'package:elevora_mobile/repositories/task_detail_repository.dart';
import 'package:elevora_mobile/screens/tasks/operation_summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'attachments_test.dart' show FakeFiles;
import 'material_management_test.dart' show FakeMaterials;

class _Reports implements ReportRepository, TaskResources {
  _Reports({this.kind = 'bakim', this.frozen = false});
  final String kind;
  final bool frozen;
  bool fail = false;
  Map<String, Object>? submitted;
  int loads = 0, previews = 0;
  Map<String, Object> saved = {};
  @override
  FakeFiles attachments(int task) => FakeFiles();
  @override
  FakeMaterials materials(int task) => FakeMaterials();
  @override
  Future<ServiceReport> report(
    int id, {
    Map<String, Object>? draft,
    bool preview = false,
  }) async {
    loads++;
    if (fail) throw AuthFailure.connection;
    if (preview) previews++;
    if (draft != null) saved = draft;
    return ServiceReport({
      'editable': !frozen,
      'historical': frozen,
      'sourceHash': 'test',
      'detail': <String, dynamic>{
        'task': <String, dynamic>{
          'id': id,
          'title': 'Deneme',
          'number': 'A1',
          'type': kind,
          'status': frozen ? 'onay_bekliyor' : 'devam_ediyor',
          'priority': 'orta',
          'overdue': false,
        },
        'planning': <String, dynamic>{'startedAt': '2026-12-14T09:00:00'},
        'checklist': [],
        'history': <String, dynamic>{'items': [], 'page': 0, 'hasNext': false},
        'action': 'CONTINUE',
        'unread': 0,
      },
      'draft': <String, dynamic>{
        ...saved,
        'lockVersion': 1,
        'version': 4,
        'contentHash': 'current',
        'declaredAt': saved['declared'] == true ? '2026-12-14T09:00:00Z' : null,
      },
      'readiness': <String, dynamic>{
        'percent': saved['declared'] == true && saved['description'] != ''
            ? 100
            : 50,
        'sections': <String, dynamic>{
          'Servis raporu açıklaması': false,
          'Görev bilgileri': true,
        },
      },
      'content': <String, dynamic>{
        'formVersion': 3,
        'assessment': 'Kullanım Dışı',
        'draft': <String, dynamic>{
          'checks': <ReportMap>[
            if (kind == 'ariza')
              {'itemId': 1, 'result': 'FAILED', 'severity': 'CRITICAL'},
          ],
        },
        'materials': <ReportMap>[
          {'name': 'Kablo', 'kind': 'USE', 'quantity': '3', 'unit': 'm'},
          {'name': 'Kapı', 'kind': 'PART', 'quantity': '1', 'unit': 'adet'},
          {'name': 'Sensör', 'kind': 'NEED', 'quantity': '1', 'unit': 'adet'},
        ],
      },
    });
  }

  @override
  Future<TaskDetail> submitReport(int id, Map<String, Object> version) async {
    submitted = version;
    return (await _Reports(frozen: true).report(id)).detail;
  }
}

Future<void> _open(WidgetTester t, _Reports repo) async {
  await t.pumpWidget(MaterialApp(home: OperationSummaryScreen(4, repo)));
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, String label) async {
  final f = find.text(label).first;
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  test(
    'Eksik rapor gönderilemez, beyan sonrası iki sürüm ve özet iletilir',
    () async {
      final repo = _Reports();
      final p = ReportProvider(4, repo);
      addTearDown(p.dispose);
      await p.load();
      expect(await p.submit(), isFalse);
      expect(repo.submitted, isNull);
      p.edit(text: 'Kapı kontrol edildi');
      p.edit(declaration: true);
      await p.save();
      expect(await p.submit(), isTrue);
      expect(repo.submitted, {
        'version': 3,
        'reportVersion': 4,
        'lockVersion': 1,
        'contentHash': 'current',
      });
    },
  );
  test(
    'Beyan içerik değişince kalkar, kayıt hatasında metin korunur',
    () async {
      final repo = _Reports();
      final p = ReportProvider(4, repo);
      addTearDown(p.dispose);
      await p.load();
      p.edit(text: 'Çığ İŞLEM üö');
      p.edit(declaration: true);
      expect(await p.save(), isTrue);
      expect(p.declared, isTrue);
      p.edit(option: 'NONE');
      p.edit(option: 'SERVICE');
      expect(p.suggestions, {'SERVICE'});
      expect(p.declared, isFalse);
      repo.fail = true;
      expect(await p.save(), isFalse);
      expect(p.dirty, isTrue);
      expect(p.description, 'Çığ İŞLEM üö');
      expect(await p.submit(), isFalse);
    },
  );
  for (final kind in ['bakim', 'ariza', 'kontrol']) {
    testWidgets('$kind dar ekranda ortak rapor ve gerçek kullanım sayısı', (
      t,
    ) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await _open(t, _Reports(kind: kind));
      expect(find.text('İşlem Özeti ve Rapor'), findsOneWidget);
      expect(find.text('Görevler'), findsOneWidget);
      expect(find.text('2 kayıt'), findsOneWidget);
      expect(find.text('Eksik Bilgileri Gör'), findsOneWidget);
      expect(find.text('Kullanım Dışı'), findsOneWidget);
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      expect(find.text('Taslak Kaydet').hitTestable(), findsOneWidget);
      if (kind == 'ariza') {
        expect(find.text('Çözülmemiş kritik uygunsuzluk'), findsOneWidget);
      }
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('Ağ hatası ve tekrar yükleme', (t) async {
    final repo = _Reports()..fail = true;
    await _open(t, repo);
    repo.fail = false;
    await tap(t, 'Tekrar Dene');
    expect(find.text('Taslak Kaydet'), findsOneWidget);
  });
  testWidgets('Türkçe taslak, çıkış koruması, ön izleme', (t) async {
    final repo = _Reports();
    await _open(t, repo);
    await t.enterText(find.byType(TextFormField).first, 'Çığ ŞĞÜ İı');
    await t.pumpAndSettle();
    await tap(t, 'Ana Sayfa');
    expect(find.text('Kaydedilmemiş Rapor'), findsOneWidget);
    await tap(t, 'İşleme Dön');
    await tap(t, 'Taslak Kaydet');
    expect(repo.saved['description'], 'Çığ ŞĞÜ İı');
    await tap(t, 'Raporu Ön İzle');
    expect(repo.previews, 1);
    expect(find.text('TASLAK'), findsOneWidget);
  });
  testWidgets('Gönderim salt okunur', (t) async {
    await _open(t, _Reports(frozen: true));
    expect(find.text('Onaya Gönder'), findsNothing);
    expect(find.text('Taslak Kaydet'), findsNothing);
    expect(find.text('Malzeme ve Parçaları Düzenle'), findsNothing);
  });
  for (final link in [
    'Malzeme ve Parçaları Düzenle',
    'Fotoğraf ve Belgeleri Düzenle',
  ]) {
    testWidgets('$link dönüşünde yenileme', (t) async {
      final repo = _Reports();
      await _open(t, repo);
      await tap(t, link);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(repo.loads, 2);
    });
  }
}
