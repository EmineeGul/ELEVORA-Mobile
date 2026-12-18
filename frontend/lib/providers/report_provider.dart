import 'package:flutter/foundation.dart';
import '../core/errors/auth_failure.dart';
import '../models/service_report.dart';
import '../repositories/task_detail_repository.dart';

class ReportProvider extends ChangeNotifier {
  ReportProvider(this.id, this.repository);
  final int id;
  final ReportRepository repository;
  ServiceReport? data;
  bool dirty = false,
      busy = false,
      declared = false,
      expired = false,
      _closed = false;
  String description = '', recommendations = '';
  Set<String> suggestions = {};
  String? error;
  int generation = 0;
  void edit({String? text, String? notes, String? option, bool? declaration}) {
    if (busy || data?.editable != true) return;
    description = text ?? description;
    recommendations = notes ?? recommendations;
    if (option != null) {
      if (!suggestions.remove(option)) {
        if (option == 'NONE') suggestions.clear();
        suggestions.remove('NONE');
        suggestions.add(option);
      }
    }
    if (recommendations.trim().isNotEmpty) suggestions.remove('NONE');
    declared = declaration ?? false;
    dirty = true;
    error = null;
    notifyListeners();
  }

  void _accept(ServiceReport value) {
    data = value;
    generation++;
    description = value.draft['description'] ?? '';
    recommendations = value.draft['recommendations'] ?? '';
    suggestions = Set<String>.from(value.draft['suggestions'] ?? []);
    declared = value.draft['declaredAt'] != null;
    dirty = false;
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (busy || _closed) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return !_closed;
    } catch (e) {
      expired = e == AuthFailure.invalidCredentials;
      if (e == AuthFailure.forbidden || e == AuthFailure.notFound) {
        data = null;
        description = '';
        recommendations = '';
        suggestions.clear();
        dirty = false;
        declared = false;
      }
      error = switch (e) {
        AuthFailure.conflict =>
          'Rapor veya görev değişti. Güncel kaydı yeniden yükleyin.',
        AuthFailure.connection || AuthFailure.timeout =>
          'Bağlantı kurulamadı. Kayıt durumunu kontrol edin.',
        AuthFailure.notFound ||
        AuthFailure.forbidden => 'Rapor bulunamadı veya erişim yetkiniz yok.',
        _ => 'İşlem doğrulanamadı. Bilgileri kontrol edip tekrar deneyin.',
      };
      return false;
    } finally {
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  Future<bool> load({bool preview = false}) => _run(() async {
    _accept(await repository.report(id, preview: preview));
  });
  Future<bool> save() => _run(() async {
    final r = data!;
    _accept(
      await repository.report(
        id,
        draft: {
          'sourceHash': r.raw['sourceHash'],
          'lockVersion': r.draft['lockVersion'],
          'description': description,
          'recommendations': recommendations,
          'suggestions': suggestions.toList(),
          'declared': declared,
        },
      ),
    );
  });
  Future<bool> submit() async {
    if (dirty || data?.ready != true) return false;
    return _run(() async {
      try {
        final result = await repository.submitReport(id, data!.submission);
        if (result.item.task.status != 'onay_bekliyor') {
          throw AuthFailure.unexpected;
        }
      } catch (e) {
        if (e == AuthFailure.invalidCredentials) rethrow;
        _accept(await repository.report(id));
        if (data!.detail.item.task.status != 'onay_bekliyor') rethrow;
      }
    });
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
