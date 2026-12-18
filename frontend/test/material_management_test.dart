import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:elevora_mobile/providers/material_management_provider.dart';
import 'package:elevora_mobile/repositories/material_repository.dart';
import 'package:elevora_mobile/repositories/attachment_repository.dart';
import 'package:elevora_mobile/screens/tasks/material_management_screen.dart';
import 'attachments_test.dart' show FakeFiles, sampleTask;

class FakeMaterials implements MaterialRepository {
  bool fail = false;
  final calls = <Fields>[];
  final rows = <Fields>[];
  final catalog = <Fields>[
    {
      'id': 1,
      'name': 'Kablo',
      'code': 'C1',
      'unit': 'Metre',
      'category': 'Elektrik',
      'divisible': true,
      'active': true,
      'tracked': false,
    },
    {
      'id': 2,
      'name': 'Röle',
      'code': 'R2',
      'unit': 'Adet',
      'category': 'Mekanik',
      'divisible': false,
      'active': true,
      'tracked': true,
    },
  ];
  @override
  Future<Fields> fetch([Fields? command]) async {
    if (command != null) {
      calls.add(command);
      if (fail) throw Exception();
      if (command['kind'] == 'USE') {
        rows.add({
          ...command,
          'created': '2026-01-01',
          'name': 'Kablo',
          'id': 1,
        });
      }
    }
    return {
      'version': 0,
      'editable': true,
      'catalog': catalog,
      'rows': rows,
      'items': <Fields>[],
      'photos': <Fields>[],
    };
  }
}

void main() {
  testWidgets('Parça değişiminde gerekçe ve her parça için ayrı seri gerekir', (
    tester,
  ) async {
    final repo = FakeMaterials();
    await tester.pumpWidget(
      MaterialApp(
        home: MaterialManagementScreen(sampleTask(), repo, FakeFiles()),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String text) async {
      final target = find.text(text).last;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('Parça Değişimi');
    await tap('Röle');
    await tap('Değişimi Kaydet');
    expect(
      find.text('Her parça için bir seri numarası girin.'),
      findsOneWidget,
    );
    expect(find.text('Bu alan zorunludur.'), findsWidgets);
    expect(repo.calls, isEmpty);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap('Kaydetmeden Çık');
    expect(find.text('Malzeme ve Parçalar'), findsOneWidget);
  });
  test('Ondalık miktar, sınır ve tam sayı', () {
    expect(thousandths('1,125', true), 1125);
    expect(thousandths('1.125', false), isNull);
    for (final v in ['0', '-1', '1.0001', '1000000000', 'NaN', '']) {
      expect(thousandths(v, true), isNull);
    }
    expect(quantityText(10000), '10');
    expect(quantityText(1250), '1,25');
  });
  test('Tek kullanım, birime göre toplam ve ihtiyaç ayrımı', () async {
    final repo = FakeMaterials();
    repo.rows.addAll([
      {'catalogId': 1, 'kind': 'USE', 'quantity': '1.250', 'unit': 'Metre'},
      {'catalogId': 1, 'kind': 'USE', 'quantity': '0.100', 'unit': 'Metre'},
      {'catalogId': 2, 'kind': 'PART', 'quantity': '1', 'unit': 'Adet'},
      {'catalogId': 2, 'kind': 'NEED', 'quantity': '5', 'unit': 'Adet'},
    ]);
    final p = MaterialManagementProvider(repo);
    await p.load();
    expect(p.types, 2);
    expect(p.replacements, 1);
    expect(p.needs, hasLength(1));
    expect(p.totals, '1,35 Metre · 1 Adet');
    p.query = '  ROLE ';
    expect(p.visible, hasLength(1));
    p.query = 'R2';
    expect(p.visible, hasLength(1));
    p.category = 'Elektrik';
    expect(p.visible, isEmpty);
    repo.fail = true;
    expect(await p.load({'kind': 'STATUS', 'used': true}), false);
    expect(p.pending, isNotNull);
    repo.fail = false;
    expect(await p.load(), true);
    expect(repo.calls.first['requestId'], repo.calls.last['requestId']);
  });
  testWidgets('Dar ekranda katalog, miktar ve kaydetme', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeMaterials();
    await tester.pumpWidget(
      MaterialApp(
        home: MaterialManagementScreen(sampleTask(), repo, FakeFiles()),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String text) async {
      final f = find.text(text).last;
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    expect(find.textContaining('TEST-013'), findsOneWidget);
    await tap('Malzeme Ekle');
    await tap('Kablo');
    await tester.tap(find.byIcon(Icons.add).last);
    await tester.pumpAndSettle();
    await tap('Malzemeyi Ekle');
    expect(repo.calls.single['quantity'], '2');
    expect(tester.takeException(), isNull);
  });
}
