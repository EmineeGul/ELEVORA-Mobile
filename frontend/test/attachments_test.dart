import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elevora_mobile/models/task_detail.dart';
import 'package:elevora_mobile/providers/attachment_provider.dart';
import 'package:elevora_mobile/repositories/attachment_repository.dart';
import 'package:elevora_mobile/screens/tasks/attachment_screen.dart';
import 'package:elevora_mobile/services/attachment_picker.dart';

TaskDetail sampleTask() => TaskDetail.fromJson({
  'task': {
    'id': 1,
    'number': 'TEST-013',
    'title': 'Kontrol',
    'type': 'bakim',
    'status': 'atandi',
    'priority': 'orta',
    'overdue': false,
  },
  'planning': <String, dynamic>{},
  'history': {'items': [], 'page': 0, 'hasNext': false},
  'checklist': [],
  'unread': 0,
  'action': 'CONTINUE',
});

class FakeFiles implements AttachmentRepository, AttachmentPicker {
  bool editable = true, fail = false;
  int calls = 0;
  List<XFile> selection = [];
  final files = <Fields>[];
  @override
  Future<List<XFile>> pick(int source) async {
    calls++;
    return selection;
  }

  @override
  Future<Fields> list() async => {
    'editable': editable,
    'limit': 10485760,
    'items': <Fields>[],
    'files': files,
  };
  @override
  Future<Preview> preview(String id, int page) => throw UnimplementedError();
  @override
  Future<void> remove(String id) async =>
      files.removeWhere((f) => f['id'] == id);
  @override
  Future<void> save(Fields fields, {Upload? upload, String? id}) async {
    if (fail) throw 'Hata';
    files.add({
      ...fields,
      'name': upload!.name,
      'id': upload.key,
      'size': upload.bytes.length,
      'mime': upload.mime,
      'created': '2026-10-01',
    });
  }
}

void main() {
  test('Dosya ve açıklama araması özgün metni korur', () {
    final provider = AttachmentProvider(FakeFiles())
      ..files = [
        {'name': 'Ölçüm.pdf', 'description': 'Bakım İşlemi'},
        {'name': 'Çığ.jpg', 'description': 'Işık ölçümü'},
      ];
    provider.query = '  BAKIM ISL ';
    expect(provider.visible.single['description'], 'Bakım İşlemi');
    provider.query = 'isik';
    expect(provider.visible.single['name'], 'Çığ.jpg');
    provider.query = 'olcum';
    expect(provider.visible, hasLength(2));
  });
  test('Çoklu seçimde onay, başarısız durum ve tekrar bağımsızdır', () async {
    final repo = FakeFiles()
      ..selection = [
        for (final name in ['a.png', 'b.jpg'])
          XFile.fromData(Uint8List(4), path: name),
      ];
    final p = AttachmentProvider(repo);
    await p.run();
    for (final file in await repo.pick(1)) {
      p.pending.add((
        upload: await readUpload(file, 10),
        fields: {'category': 'GENEL'},
      ));
    }
    expect(p.pending.first.upload.key, isNot(p.pending.last.upload.key));
    expect(p.stateOf(p.pending.first.upload), 'Yükleme Bekliyor');
    await p.run(() => p.send(p.pending.first));
    expect(p.photos, 1);
    repo.fail = true;
    expect(await p.retry(), false);
    expect(p.stateOf(p.pending.single.upload), 'Yükleme Başarısız');
    p.tab = 2;
    expect(
      p.showPending(p.pending.single.upload, p.pending.single.fields),
      false,
    );
    repo.fail = false;
    expect(await p.retry(), true);
    expect(p.photos, 2);
  });
  test('Seçilen dosya boyutu ve türü okunmadan önce kontrol edilir', () async {
    final file = XFile.fromData(Uint8List(20), path: 'test.pdf');
    expect(readUpload(file, 10), throwsA(isA<String>()));
    expect(
      readUpload(XFile.fromData(Uint8List(2), path: 'test.exe'), 10),
      throwsA(isA<String>()),
    );
    expect((await readUpload(file, 20)).mime, 'application/pdf');
  });
  testWidgets('PDF onaylanmadan yüklenmez, geri tuşu değişiklikleri korur', (
    tester,
  ) async {
    final repo = FakeFiles()
      ..selection = [XFile.fromData(Uint8List(10), path: 'test.pdf')];
    await tester.pumpWidget(
      MaterialApp(home: AttachmentScreen(sampleTask(), repo, picker: repo)),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      final finder = find.text(label).last;
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap('Belge Ekle');
    expect(repo.files, isEmpty);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Belgeyi Kaydet'),
          )
          .onPressed,
      isNull,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap('İşleme Dön');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tap('Teknik Doküman');
    await tap('Belgeyi Kaydet');
    expect(repo.files.single['category'], 'TEKNIK');
    expect(find.text('0 fotoğraf ve 1 belge kaydedildi.'), findsOneWidget);
    await tap('Fotoğraflar (0)');
    expect(find.text('Görev Belgeleri'), findsNothing);
    await tap('Belgeler (1)');
    expect(find.text('Görev Fotoğrafları'), findsNothing);
  });
  test(
    'Doğrulanmış sayılar, birleşik filtre ve aynı anahtarla tekrar',
    () async {
      final repo = FakeFiles()..fail = true;
      final p = AttachmentProvider(repo);
      p.pending.add((
        upload: (
          name: 'kontrol.pdf',
          mime: 'application/pdf',
          bytes: Uint8List(1),
          key: 'a',
        ),
        fields: {'description': 'deneme', 'category': 'TEST'},
      ));
      expect(await p.retry(), false);
      expect(p.pending, hasLength(1));
      expect(p.docs, 0);
      repo.fail = false;
      expect(await p.retry(), true);
      expect(p.docs, 1);
      expect(p.pending, isEmpty);
      p.tab = 1;
      expect(p.visible, isEmpty);
      p.tab = 2;
      p.query = 'deneme';
      p.category = 'TEST';
      expect(p.visible, hasLength(1));
      p.date = DateTime(2025);
      expect(p.visible, isEmpty);
      p.clear();
      expect(p.visible, hasLength(1));
      expect(categories(true, false), isNot(contains('PARCA')));
      expect(categories(false, false), contains('PARCA'));
    },
  );
  for (final edit in [true, false]) {
    testWidgets('Dar ekran, gerçek görev, düzenleme izni $edit', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = FakeFiles()..editable = edit;
      await tester.pumpWidget(
        MaterialApp(home: AttachmentScreen(sampleTask(), repo, picker: repo)),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('TEST-013'), findsOneWidget);
      expect(find.text('Fotoğraf Çek'), edit ? findsOneWidget : findsNothing);
      if (edit) {
        await tester.ensureVisible(find.text('Fotoğraf Çek'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Fotoğraf Çek'));
        await tester.pumpAndSettle();
        expect(repo.calls, 1);
        expect(repo.files, isEmpty);
      }
      expect(find.text('0 fotoğraf ve 0 belge kaydedildi.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
