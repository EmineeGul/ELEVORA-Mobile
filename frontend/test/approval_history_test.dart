import 'dart:convert';
import 'dart:io';
import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/models/approval_history.dart';
import 'package:elevora_mobile/models/service_report.dart';
import 'package:elevora_mobile/models/task_detail.dart';
import 'package:elevora_mobile/providers/approval_history_provider.dart';
import 'package:elevora_mobile/repositories/approval_repository.dart';
import 'package:elevora_mobile/screens/tasks/approval_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:elevora_mobile/repositories/auth_repository.dart';
import 'package:elevora_mobile/repositories/task_detail_repository.dart';
import 'package:elevora_mobile/services/task_api.dart';
import 'package:elevora_mobile/services/auth_api.dart';
import 'auth_test_fixtures.dart';
import 'package:flutter_test/flutter_test.dart';

class _Records implements ApprovalRepository {
  String category = 'correction';
  String signature = 'UNSIGNED';
  bool fail = false, empty = false, saved = false, failSection = false;
  int requests = 0, sections = 0, changes = 0;
  Map<String, String> query = {};
  final ReportMap task = {
    'id': 7,
    'title': 'Çığ Örneği',
    'number': 'G-01',
    'type': 'bakim',
    'status': 'duzeltme_bekliyor',
    'overdue': false,
    'priority': 'orta',
  };
  ReportMap get row => {
    ...task,
    'category': category,
    'report': 'SR-01',
    'submission': 23,
    'version': 1,
    'decision': switch (category) {
      'completed' => 'YEREL_ONAY',
      'pending' => 'YEREL_BEKLIYOR',
      _ => 'YEREL_IADE',
    },
    'signature': signature,
    'note': 'Kapıyı inceleyin',
    'technician': 'Test',
    'reviewer': 'Yetkili',
    'fresh': true,
    'reason': 'Diğer',
    'explanation': 'Ulaşılamadı',
    'submitted': '2026-12-18T10:00:00Z',
    'reviewed': '2026-12-19T10:00:00Z',
  };
  @override
  Future<ApprovalPage> page(Map<String, String> params) async {
    query = params;
    requests++;
    if (fail) throw AuthFailure.connection;
    return ApprovalPage({
      'items': <ReportMap>[
        if (!empty) {...row, 'id': params['page'] == '1' ? 8 : 7},
      ],
      'counts': {'all': 2, category: 2},
      'total': empty ? 0 : 2,
      'unread': 1,
      'hasNext': params['page'] == '0' && !empty,
      'revision': 'key',
      'companyDate': '2026-12-19',
    });
  }

  @override
  Future<List<int>> options(String key, String search) async => [42];
  @override
  Future<ReportMap> section(int id, bool timeline, int page) async {
    sections++;
    if (failSection) throw AuthFailure.unavailable;
    return {
      'items': <ReportMap>[
        if (timeline)
          {'kind': 'REVIZYON_BASLATILDI', 'moment': '2026-12-19T12:00:00Z'}
        else
          {...row, 'id': 23, 'sequence': 1},
      ],
      'hasNext': false,
    };
  }

  @override
  Future<ServiceReport> report(int id, int submission) async {
    expect(id, 7);
    expect(submission, 23);
    return archivedReport({
      'content': <String, dynamic>{
        'task': task,
        'serviceReport': <String, dynamic>{
          'number': 'SR-01',
          'description': 'Geçmiş sürüm Çığ',
          'version': 1,
        },
        'draft': <String, dynamic>{},
        'milliseconds': 30000,
      },
      'decision': 'YEREL_IADE',
      'signature': 'UNSIGNED',
    });
  }

  @override
  Future<bool> download(int id, int submission, String decision) async {
    expect(id, 7);
    expect(submission, 23);
    if (fail) throw AuthFailure.unexpected;
    return saved;
  }

  @override
  Future<TaskDetail> revise(int id, bool started) async {
    changes++;
    if (fail) throw AuthFailure.unexpected;
    return (await report(id, 23)).detail;
  }
}

Future<void> open(WidgetTester t, ApprovalRepository repo) async {
  await t.pumpWidget(MaterialApp(home: ApprovalHistoryScreen(repo)));
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, String label) async {
  final item = find.text(label).first;
  await t.ensureVisible(item);
  await t.pumpAndSettle();
  await t.tap(item);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Görev geçmişi oturumlu API sözleşmesini kullanır', (t) async {
    final source = File('../backend/target/approval-history-contract.json');
    final contract = source.existsSync()
        ? jsonDecode(source.readAsStringSync()) as ReportMap
        : null;
    final client = ControlledClient((request) async {
      if (request.path == '/api/auth/login') {
        return sessionJson(role: 'FIELD_PERSONNEL');
      }
      expect(request.bearer, 'access-1');
      if (contract != null) return contract[request.path]!;
      expect(request.path, '/api/tasks/history');
      return <String, dynamic>{
        'items': <ReportMap>[_Records().row],
        'counts': {'all': 1, 'correction': 1},
        'total': 1,
        'hasNext': false,
        'unread': 1,
        'revision': 'r',
        'companyDate': '2026-12-19',
      };
    });
    final auth = MobileAuthRepository(
      AuthApi(client),
      MemorySecureStore(),
      backendOrigin: client.baseUrl,
    );
    await auth.login('hesap@example.test', 'input-only', rememberEmail: false);
    final repo = MobileTaskDetailRepository(TaskApi(client), auth);
    await t.pumpWidget(
      MaterialApp(home: ApprovalHistoryScreen(repo.approvals)),
    );
    await t.pumpAndSettle();
    expect(find.text('1 kayıt bulundu'), findsOneWidget);
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, -470));
    await t.pumpAndSettle();
    if (contract == null) {
      expect(find.text('Çığ Örneği'), findsOneWidget);
    } else {
      expect(
        find.text('Görev yetkili yönetici tarafından onaylandı.'),
        findsOneWidget,
      );
      await tap(t, 'Raporu Gör');
      expect(find.text('İşlem ölçüldü. Çığ ŞĞÜ'), findsOneWidget);
      expect(find.textContaining('Sürüm 2'), findsWidgets);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.drag(find.byType(CustomScrollView).first, const Offset(0, -470));
      await t.pumpAndSettle();
      await tap(t, 'Değerlendirme Geçmişi');
      expect(find.text('Kontrol'), findsWidgets);
    }
  });
  test(
    'Sayfalama aynı görünümü kullanır, sıralama ve filtreler sıfırlanır',
    () async {
      final repo = _Records();
      final p = ApprovalHistoryProvider(repo);
      addTearDown(p.dispose);
      await p.load();
      await p.load(more: true);
      expect(repo.query['revision'], 'key');
      expect(p.rows.map((e) => e['id']), [7, 8]);
      p.order('priority');
      expect(repo.query['sort'], 'priority');
      p.apply({'status': 'pending', 'type': 'ariza', 'signature': 'SIGNED'});
      expect(repo.query['type'], 'ariza');
      expect(repo.query['status'], 'pending');
      p.clear();
      expect(repo.query.containsKey('signature'), false);
      expect(repo.query['sort'], 'newest');
    },
  );
  testWidgets(
    'İstatistik, uyarı, arama ve durum sekmesi aynı sorguyu yönetir',
    (t) async {
      final repo = _Records();
      await open(t, repo);
      expect(find.text('2 Görev İçin Düzeltme İstendi'), findsOneWidget);
      expect(find.text('2'), findsNWidgets(2));
      await tap(t, 'Düzeltmeleri Gör');
      expect(repo.query['status'], 'correction');
      await tap(t, 'Tamamlanan');
      expect(repo.query['status'], 'completed');
      await tap(t, 'Tümü (2)');
      expect(repo.query['status'], 'all');
      final before = repo.requests;
      await t.enterText(find.byType(TextField), 'Işık');
      await t.enterText(find.byType(TextField), 'Çığ');
      await t.pump(const Duration(milliseconds: 351));
      await t.pumpAndSettle();
      expect(repo.requests, before + 1);
      expect(repo.query['search'], 'Çığ');
      await tap(t, 'En yeni işlem');
      await tap(t, 'En eski işlem');
      expect(repo.query['sort'], 'oldest');
    },
  );
  testWidgets('Son 7 gün, müşteri ve filtreleri temizleme', (t) async {
    final repo = _Records();
    await open(t, repo);
    final button = find.byTooltip('Görevleri Filtrele');
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pumpAndSettle();
    await tap(t, 'Son 7 Gün');
    await tap(t, 'Müşteri');
    await tap(t, 'Müşteri #42');
    await tap(t, 'Filtreleri Uygula');
    expect(repo.query['dateFrom'], '2026-12-13');
    expect(repo.query['customerId'], '42');
    await tap(t, 'Filtreleri Temizle');
    expect(repo.query.containsKey('dateFrom'), false);
  });
  for (final entry in const {
    'pending': 'Onay Bekliyor',
    'completed': 'Tamamlandı',
    'correction': 'Düzeltme İstendi',
    'cancelled': 'İptal Edildi',
  }.entries) {
    testWidgets('${entry.value} kartı, dar ekran ve yetkiler', (t) async {
      t.view.physicalSize = const Size(320, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = _Records()..category = entry.key;
      if (entry.key == 'completed') repo.signature = 'SIGNED';
      if (entry.key == 'correction') repo.signature = 'INVALID';
      await open(t, repo);
      expect(find.text('Görevler'), findsOneWidget);
      expect(find.text('Ayarlar'), findsOneWidget);
      await t.drag(find.byType(CustomScrollView).first, const Offset(0, -430));
      await t.pumpAndSettle();
      expect(find.text(entry.value), findsWidgets);
      expect(
        find.text('Düzeltmeleri Yap'),
        entry.key == 'correction' ? findsOneWidget : findsNothing,
      );
      expect(find.text('Onayla'), findsNothing);
      expect(find.text('Reddet'), findsNothing);
      if (entry.key != 'cancelled') {
        expect(find.text(signatureLabels[repo.signature]!), findsOneWidget);
      }
      if (entry.key != 'correction') {
        expect(find.text('Düzeltmeleri Gör'), findsNothing);
      }
      expect(t.takeException(), isNull);
    });
  }
  testWidgets(
    'Kart ayrıntıları gerektiğinde yüklenir ve hata kartı kilitlemez',
    (t) async {
      final repo = _Records();
      await open(t, repo);
      expect(repo.sections, 0);
      await t.drag(find.byType(CustomScrollView).first, const Offset(0, -470));
      await t.pumpAndSettle();
      repo.failSection = true;
      await tap(t, 'İşlem Geçmişi');
      expect(find.text('Görev geçmişi yüklenemedi.'), findsOneWidget);
      repo.failSection = false;
      await tap(t, 'Tekrar Dene');
      expect(find.text('Revizyon başlatıldı'), findsOneWidget);
      await tap(t, 'Değerlendirme Geçmişi');
      expect(find.textContaining('Ulaşılamadı'), findsOneWidget);
      expect(find.text('Kapıyı inceleyin'), findsWidgets);
    },
  );
  testWidgets('Revizyon açık onay bekler ve hatada yönlendirme yapmaz', (
    t,
  ) async {
    final repo = _Records();
    await open(t, repo);
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, -470));
    await t.pumpAndSettle();
    await tap(t, 'Düzeltmeleri Yap');
    expect(repo.changes, 0);
    repo.fail = true;
    await t.tap(find.widgetWithText(FilledButton, 'Revizyonu Başlat'));
    await t.pumpAndSettle();
    expect(repo.changes, 1);
    expect(find.text('Revizyon başlatılamadı.'), findsOneWidget);
  });
  testWidgets('PDF iptal, hata, başarı ve değişmez rapor görünümü', (t) async {
    final repo = _Records()..category = 'completed';
    await open(t, repo);
    await tap(t, 'PDF İndir');
    expect(find.text('PDF kaydedildi.'), findsNothing);
    repo.fail = true;
    await tap(t, 'PDF İndir');
    expect(find.text('PDF dosyası indirilemedi.'), findsOneWidget);
    repo.fail = false;
    repo.saved = true;
    await tap(t, 'PDF İndir');
    expect(find.text('PDF kaydedildi.'), findsOneWidget);
    await tap(t, 'Raporu Gör');
    expect(find.text('Geçmiş sürüm Çığ'), findsOneWidget);
    expect(find.text('Taslak Kaydet'), findsNothing);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(repo.requests, 2);
  });
  testWidgets('Bağlantı hatası, boş liste, çekerek yenileme', (t) async {
    final repo = _Records()
      ..empty = true
      ..fail = true;
    await open(t, repo);
    expect(find.text('Bağlantı hatası oluştu.'), findsOneWidget);
    expect(find.text('Henüz İşlem Geçmişiniz Yok'), findsNothing);
    repo.fail = false;
    await tap(t, 'Tekrar Dene');
    expect(find.text('Henüz İşlem Geçmişiniz Yok'), findsOneWidget);
    await t.ensureVisible(find.text('Onay ve İşlem Geçmişi'));
    await t.pumpAndSettle();
    final view = t.widget<CustomScrollView>(
      find.byType(CustomScrollView).first,
    );
    view.controller!.jumpTo(0);
    await t.pumpAndSettle();
    final drag = await t.startGesture(const Offset(60, 120));
    for (int i = 0; i < 8; i++) {
      await drag.moveBy(const Offset(0, 50));
      await t.pump(const Duration(milliseconds: 60));
    }
    await drag.up();
    await t.pumpAndSettle();
    expect(repo.requests, 3);
  });
  testWidgets('Açık onaydan sonra teknik işlem için görev döner', (t) async {
    final repo = _Records();
    Object? result;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) => Scaffold(
            body: HistoryLink(() async {
              result = await Navigator.push<Object>(
                c,
                MaterialPageRoute<Object>(
                  builder: (_) => ApprovalHistoryScreen(repo),
                ),
              );
            }),
          ),
        ),
      ),
    );
    await tap(t, 'Onay ve İşlem Geçmişi');
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, -470));
    await t.pumpAndSettle();
    await tap(t, 'Düzeltmeleri Yap');
    expect(result, isNull);
    await t.tap(find.widgetWithText(FilledButton, 'Revizyonu Başlat'));
    await t.pumpAndSettle();
    expect((result as TaskDetail).item.task.id, 7);
  });
}
