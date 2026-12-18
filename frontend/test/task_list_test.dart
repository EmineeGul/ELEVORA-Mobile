import 'dart:async';

import 'package:elevora_mobile/core/errors/auth_failure.dart';
import 'package:elevora_mobile/models/task_list.dart';
import 'package:elevora_mobile/providers/task_list_provider.dart';
import 'package:elevora_mobile/repositories/task_repository.dart';
import 'package:elevora_mobile/screens/tasks/task_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Tasks implements TaskRepository {
  final requests = <Map<String, String>>[];
  final responses = <Completer<TaskPage>>[];

  @override
  Future<TaskPage> list(Map<String, String> query) {
    requests.add(query);
    final response = Completer<TaskPage>();
    responses.add(response);
    return response.future;
  }

  @override
  Future<List<int>> customers(String search) async => [42];
}

TaskPage _page(int index, List<int> ids, {bool hasNext = false}) =>
    TaskPage.fromJson({
      'page': index,
      'total': ids.length,
      'hasNext': hasNext,
      'counts': {
        'all': ids.length,
        'pending': ids.length,
        'inProgress': 0,
        'approval': 0,
        'completed': 0,
      },
      'unread': 2,
      'companyDate': '2026-12-13',
      'items': [
        for (final id in ids)
          {
            'id': id,
            'number': 'GRV-$id',
            'title': 'Görev $id',
            'type': 'ariza',
            'status': 'atandi',
            'priority': 'kritik',
            'overdue': false,
          },
      ],
    });

void main() {
  testWidgets('Türkçe görev sorgusu korunur ve boş sonuç gösterilir', (
    tester,
  ) async {
    final repository = _Tasks();
    final provider = TaskListProvider(repository);
    addTearDown(provider.dispose);
    provider.refresh();
    repository.responses.first.complete(_page(0, [1]));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskListScreen(tasks: provider, onTask: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    const query = 'bakım çÇğĞıIiİöÖşŞüÜ';
    await tester.enterText(find.byType(TextField).first, query);
    await tester.pump(const Duration(milliseconds: 400));
    expect(repository.requests.last['search'], query);
    repository.responses.last.complete(_page(0, []));
    await tester.pumpAndSettle();
    expect(find.text('Görev bulunamadı'), findsOneWidget);
  });
  testWidgets('debounces search and ignores older responses', (tester) async {
    final repository = _Tasks();
    final provider = TaskListProvider(repository);
    addTearDown(provider.dispose);
    provider.refresh();
    provider.searchFor('a');
    await tester.pump(const Duration(milliseconds: 200));
    provider.searchFor('  çağrı ');
    await tester.pump(const Duration(milliseconds: 349));
    expect(repository.requests, hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(repository.requests.last, containsPair('search', 'çağrı'));
    repository.responses.last.complete(_page(0, [3]));
    await tester.pump();
    repository.responses.first.complete(_page(0, [1]));
    await tester.pump();
    expect(provider.items.single.task.id, 3);
  });

  test('page errors preserve records and retry merges unique IDs', () async {
    final repository = _Tasks();
    final provider = TaskListProvider(repository);
    addTearDown(provider.dispose);
    final first = provider.refresh();
    repository.responses[0].complete(_page(0, [1], hasNext: true));
    await first;
    final second = provider.more();
    await provider.more();
    expect(repository.requests, hasLength(2));
    repository.responses[1].completeError(AuthFailure.connection);
    await second;
    expect(provider.items.single.task.id, 1);
    expect(provider.nextFailure, AuthFailure.connection);
    final retry = provider.more();
    repository.responses[2].complete(_page(1, [1, 2]));
    await retry;
    expect(provider.items.map((item) => item.task.id), [1, 2]);
    await provider.more();
    expect(repository.requests, hasLength(3));
  });

  testWidgets(
    'shows empty and error states, and applies only confirmed filters at 320 px',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = _Tasks();
      final provider = TaskListProvider(repository);
      addTearDown(provider.dispose);
      provider.refresh();
      repository.responses.first.completeError(AuthFailure.connection);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListScreen(tasks: provider, onTask: (_) {}),
          ),
        ),
      );
      await tester.pump();
      expect(find.text(AuthFailure.connection.message), findsOneWidget);
      await tester.tap(find.text('Tekrar Dene'));
      repository.responses.last.complete(_page(0, []));
      await tester.pumpAndSettle();
      expect(
        find.text('Henüz size atanmış bir görev bulunmuyor.'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Görevleri Filtrele'));
      await tester.pumpAndSettle();
      expect(find.text('Görevleri Filtrele'), findsOneWidget);
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arıza Müdahalesi').last);
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Görevleri Filtrele'))).pop();
      await tester.pumpAndSettle();
      expect(provider.filters.values, isEmpty);

      await tester.tap(find.byTooltip('Görevleri Filtrele'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arıza Müdahalesi').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Filtreleri Uygula'));
      await tester.tap(find.text('Filtreleri Uygula'));
      repository.responses.last.complete(_page(0, []));
      await tester.pumpAndSettle();
      expect(repository.requests.last, containsPair('type', 'ariza'));
      await tester.ensureVisible(find.text('Filtreleri Temizle'));
      await tester.tap(find.text('Filtreleri Temizle'));
      repository.responses.last.complete(_page(0, [1]));
      await tester.pumpAndSettle();
      expect(provider.filters.values, isEmpty);
      expect(find.text('Görev 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
