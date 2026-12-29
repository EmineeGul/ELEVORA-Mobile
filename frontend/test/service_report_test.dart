import 'dart:typed_data';

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/models/service_report.dart';
import 'package:elevora_mobile/models/task_detail.dart';
import 'package:elevora_mobile/providers/report_provider.dart';
import 'package:elevora_mobile/repositories/task_detail_repository.dart';
import 'package:elevora_mobile/screens/tasks/operation_summary_screen.dart';
import 'package:elevora_mobile/widgets/signature_pad.dart';
import 'package:elevora_mobile/providers/delivery_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'attachments_test.dart' show FakeFiles;
import 'material_management_test.dart' show FakeMaterials;

class _Reports implements DeliveryRepository, TaskResources {
  ReportMap record = {
    'version': 0,
    'ready': false,
    'reportVersion': 4,
    'reportHash': 'current',
    'declaration': 'Teslim beyanı',
    'declarationVersion': '1.0',
    'checks': <String, dynamic>{'Müşteri imzası': false},
  };
  Map<String, Object>? deliveryBody;
  @override
  Future<ReportMap> delivery(
    int id, {
    String path = '',
    Map<String, Object>? body,
  }) async {
    if (fail) throw AuthFailure.connection;
    if (body != null) {
      deliveryBody = body;
      record = {
        ...record,
        'fields': body['fields'],
        'version': (record['version'] as int) + 1,
        'ready': path != '/draft',
        'status': path == '/unsigned'
            ? 'UNSIGNED'
            : path == '/draft'
            ? 'DRAFT'
            : 'SIGNED',
      };
    }
    return record;
  }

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
        'number': 'SR-test',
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
    if (fail) throw AuthFailure.connection;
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
  _Reports readyRepo() =>
      _Reports()..saved = {'declared': true, 'description': 'Ölçüm'};
  testWidgets('İmzasız taslakta yorum gerekçe değildir, geçerli gerekçe kaydedilip gönderilir', (t) async {
    final repo = readyRepo();
    repo.record.addAll({
      'status': 'DRAFT', 'version': 2,
      'fields': {'unsigned': true, 'comment': 'örnek'},
      'checks': <String, dynamic>{'İmzasız gönderim gerekçesi': false},
    });
    await _open(t, repo);
    await tap(t, 'Müşteri İmzası');
    const submit = 'Yönetici Onayına Gönder';
    bool enabled() => t.widget<FilledButton>(find.widgetWithText(FilledButton, submit)).onPressed != null;
    expect(enabled(), isFalse);
    await tap(t, 'İmza alınamama nedenini seçin.');
    await t.tap(find.byType(DropdownButtonFormField<String>).first);
    await t.pumpAndSettle();
    await tap(t, 'Diğer');
    expect(enabled(), isFalse);
    final explanation = find.byType(TextFormField).first;
    await t.enterText(explanation, '   ');
    await t.pumpAndSettle();
    expect(enabled(), isFalse);
    await t.enterText(explanation, 'Yetkili toplantıda');
    await t.pumpAndSettle();
    expect(enabled(), isTrue);
    expect(find.text('Bekliyor'), findsNothing);
    await tap(t, 'Taslak Kaydet');
    expect(repo.record['status'], 'DRAFT');
    expect(enabled(), isTrue);
    await tap(t, submit);
    await tap(t, 'Onaya Gönder');
    expect(repo.record['status'], 'UNSIGNED');
    expect((repo.record['fields'] as Map)['explanation'], 'Yetkili toplantıda');
    expect(repo.submitted?['deliveryVersion'], 4);
  });
  test(
    'İmzalı kayıt beyan sürümünü ve çizimi yollar, yeniden onay ister',
    () async {
      final repo = readyRepo();
      final p = DeliveryProvider(4, repo, await repo.report(4));
      addTearDown(p.dispose);
      await p.load();
      p.edit('name', 'Çağrı Örnek');
      p.edit('authority', 'Bina Yöneticisi');
      p.edit('accepted', true);
      expect(await p.save(), isFalse);
      p.edit('ink', true);
      expect(
        await p.save(draw: () async => Uint8List.fromList([137, 80, 78, 71])),
        isTrue,
      );
      expect(repo.deliveryBody!['png'], 'iVBORw==');
      expect(repo.deliveryBody!['accepted'], true);
      expect(repo.deliveryBody!['declarationVersion'], '1.0');
      expect(p.canSubmit, isTrue);
      expect(p.data!.signed, isTrue);
      expect(p.accepted, isFalse);
      expect(p.ink, isFalse);
      p.edit('ink', true);
      expect(p.canSave, isFalse);
      expect(p.canSubmit, isFalse);
    },
  );

  testWidgets('Beyan tek başına da taslak uyarısı gerektirir', (t) async {
    final repo = readyRepo();
    await _open(t, repo);
    await tap(t, 'Müşteri İmzası');
    await tap(t, 'Yukarıdaki teslim beyanını okudum ve onaylıyorum.');
    await tap(t, 'Taslak Kaydet');
    expect(
      find.textContaining('Çizim ve müşteri beyanı kaydedilmez'),
      findsOneWidget,
    );
    await tap(t, 'Vazgeç');
    expect(repo.deliveryBody, isNull);
  });
  test(
    'Teslim kaydı, zorunlu gerekçe, ağ hatası ve sürümlü gönderim',
    () async {
      final repo = readyRepo();
      final p = DeliveryProvider(4, repo, await repo.report(4));
      addTearDown(p.dispose);
      await p.load();
      expect(p.canSubmit, isFalse);
      p.edit('unsigned', true);
      p.edit('reason', 'Diğer');
      expect(await p.save(), isFalse);
      p.edit('explanation', 'İşlem denendi');
      expect(p.canSubmit, isTrue);
      expect(await p.save(), isTrue);
      expect(p.canSubmit, isTrue);
      expect(repo.deliveryBody!['accepted'], false);
      repo.fail = true;
      expect(await p.submit(), isFalse);
      expect(p.error, isNotNull);
      expect(repo.submitted, isNull);
      repo.fail = false;
      expect(await p.submit(), isTrue);
      expect(repo.submitted!['deliveryVersion'], 1);
    },
  );
  test('İmza için ad, diğer yetki, çizim ve beyan birlikte gerekli', () async {
    final repo = readyRepo();
    final p = DeliveryProvider(4, repo, await repo.report(4));
    addTearDown(p.dispose);
    await p.load();
    p.edit('name', 'Çığ ŞĞÜ');
    p.edit('authority', 'Yetkili Diğer Kişi');
    p.edit('accepted', true);
    expect(p.canSave, isFalse);
    p.edit('other', 'Temsilci');
    p.edit('ink', true);
    expect(p.canSave, isFalse);
    p.edit('accepted', true);
    expect(p.canSave, isTrue);
    p.edit('ink', false);
    expect(p.canSave, isFalse);
    expect(p.accepted, isFalse);
    expect(await p.save(draft: true), isTrue);
    expect(repo.deliveryBody!.containsKey('png'), false);
    expect(p.canSubmit, isFalse);
    repo.record['reportHash'] = 'changed';
    expect(await p.load(), isFalse);
    expect(p.stale, isTrue);
  });
  testWidgets('İmza alanı çizimi kabul eder, kaydırmayı önler ve temizlenir', (
    t,
  ) async {
    bool ink = false;
    final key = GlobalKey<SignaturePadState>();
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scroll,
            child: Column(
              children: [
                SignaturePad((v) => ink = v, key: key),
                const SizedBox(height: 1000),
              ],
            ),
          ),
        ),
      ),
    );
    final gesture = await t.startGesture(
      t.getCenter(find.byType(SignaturePad)),
    );
    await gesture.moveBy(const Offset(25, -40));
    await gesture.moveBy(const Offset(30, 30));
    await gesture.up();
    await t.pump();
    expect(scroll.offset, 0);
    expect(ink, isTrue);
    expect(find.text('İmzanızı buraya atınız.'), findsNothing);
    final png = await t.runAsync(() => key.currentState!.png());
    expect(png!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    key.currentState!.clear();
    await t.pump();
    expect(ink, isFalse);
    expect(find.text('İmzanızı buraya atınız.'), findsOneWidget);
  });
  testWidgets(
    'Görevi Bitir hazır raporu imzaya taşır, hata başarı göstermez ve onay sonrası döner',
    (t) async {
      final repo = readyRepo();
      repo.record.addAll({
        'ready': true,
        'status': 'UNSIGNED',
        'fields': {
          'unsigned': true,
          'reason': 'Diğer',
          'explanation': 'Deneme',
        },
      });
      Object? result;
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await Navigator.push<Object>(
                    context,
                    MaterialPageRoute<Object>(
                      builder: (_) =>
                          OperationSummaryScreen(4, repo, finish: true),
                    ),
                  );
                },
                child: const Text('Başla'),
              ),
            ),
          ),
        ),
      );
      await tap(t, 'Başla');
      expect(find.text('Müşteri İmzası'), findsOneWidget);
      repo.fail = true;
      await tap(t, 'Yönetici Onayına Gönder');
      await tap(t, 'Onaya Gönder');
      expect(find.textContaining('Bağlantı kurulamadı'), findsOneWidget);
      expect(find.text('Yönetici Onayı Bekleniyor'), findsNothing);
      expect(result, isNull);
      repo.fail = false;
      await tap(t, 'Yönetici Onayına Gönder');
      await tap(t, 'Onaya Gönder');
      expect(result, 'submitted');
      expect(repo.submitted!['deliveryVersion'], 0);
    },
  );
  testWidgets(
    'Dar ekranda rapordan imzaya, taslağa ve imzasız girişime geçiş',
    (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = readyRepo();
      repo.record['changed'] = true;
      repo.record['status'] = 'INVALID';
      await _open(t, repo);
      await tap(t, 'Müşteri İmzası');
      expect(find.text('Görevler'), findsOneWidget);
      expect(find.text('Deneme'), findsOneWidget);
      expect(find.textContaining('SR-test'), findsWidgets);
      expect(find.text('Rapor değişti. Yeniden imza alın.'), findsWidgets);
      expect(
        t
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'İmzayı Kaydet'),
            )
            .onPressed,
        isNull,
      );
      expect(
        t
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Yönetici Onayına Gönder'),
            )
            .onPressed,
        isNull,
      );
      await t.enterText(find.byType(TextFormField).first, 'Çağrı Örnek');
      t.view.viewInsets = const FakeViewPadding(bottom: 360);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      expect(find.text('Taslak Kaydet').hitTestable(), findsOneWidget);
      expect(t.takeException(), isNull);
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      await tap(t, 'Ana Sayfa');
      expect(find.text('Kaydedilmemiş değişiklikler'), findsOneWidget);
      await tap(t, 'İşleme Dön');
      await tap(t, 'Taslak Kaydet');
      expect((repo.deliveryBody!['fields'] as Map)['name'], 'Çağrı Örnek');
      await tap(t, 'İmza Almadan Devam Et');
      expect(find.byType(SignaturePad), findsNothing);
      expect(find.text('Girişimi Kaydet'), findsOneWidget);
      expect(
        t
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Girişimi Kaydet'),
            )
            .onPressed,
        isNull,
      );
      expect(t.takeException(), isNull);
    },
  );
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
