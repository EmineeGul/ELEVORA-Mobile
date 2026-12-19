import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/errors/auth_failure.dart';
import '../models/approval_history.dart';
import '../models/service_report.dart';
import '../models/task_detail.dart';
import '../repositories/approval_repository.dart';

class ApprovalHistoryProvider extends ChangeNotifier {
  ApprovalHistoryProvider(this._repo);
  final ApprovalRepository _repo;
  ApprovalPage? data;
  List<ReportMap> rows = [];
  Map<String, String> filters = {};
  String status = 'all', sort = 'newest', search = '';
  int _request = 0, _page = 0, generation = 0;
  bool busy = false, working = false, _disposed = false, expired = false;
  String? error, message;
  Timer? _timer;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  String _error(Object e, String fallback) {
    if (e == AuthFailure.invalidCredentials) expired = true;
    return switch (e) {
      AuthFailure.forbidden ||
      AuthFailure.invalidCredentials => 'Yetkisiz erişim.',
      AuthFailure.connection ||
      AuthFailure.timeout => 'Bağlantı hatası oluştu.',
      AuthFailure.conflict =>
        'Görev bilgileri değişti. Yenileyip tekrar deneyin.',
      AuthFailure.notFound => 'Kayıt bulunamadı veya erişim yetkiniz yok.',
      _ => fallback,
    };
  }

  Future<void> load({bool more = false}) async {
    if (_disposed || more && (busy || data?.more != true)) return;
    _timer?.cancel();
    final request = ++_request;
    final page = more ? _page + 1 : 0;
    busy = true;
    error = null;
    message = null;
    if (!more) {
      rows = [];
      data = null;
      generation++;
    }
    _notify();
    try {
      final result = await _repo.page({
        ...filters,
        'status': status,
        'sort': sort,
        'search': search.trim(),
        'page': '$page',
        if (more) 'revision': data!.revision,
      });
      if (request != _request || _disposed) return;
      _page = page;
      data = result;
      rows = [...rows, ...result.items];
    } catch (e) {
      if (request != _request || _disposed) return;
      if (more && e == AuthFailure.conflict) {
        await load();
        return;
      }
      error = _error(e, 'Görev geçmişi yüklenemedi.');
    } finally {
      if (request == _request) {
        busy = false;
        _notify();
      }
    }
  }

  void searchFor(String value) {
    search = value;
    _timer?.cancel();
    _request++;
    busy = true;
    _notify();
    _timer = Timer(const Duration(milliseconds: 350), load);
  }

  void select(String value) {
    status = value;
    load();
  }

  void order(String value) {
    sort = value;
    load();
  }

  void apply(Map<String, String> values) {
    filters = {...values};
    status = filters.remove('status') ?? 'all';
    load();
  }

  void clear() {
    search = '';
    sort = 'newest';
    apply({});
  }

  Future<List<int>> options(String key, String text) =>
      _repo.options(key, text);
  Future<ReportMap> section(int id, bool timeline, int page) async {
    try {
      return await _repo.section(id, timeline, page);
    } catch (e) {
      if (e == AuthFailure.invalidCredentials) {
        expired = true;
        _notify();
      }
      rethrow;
    }
  }

  Future<T?> _run<T>(Future<T> Function() action, String failure) async {
    if (working || _disposed) return null;
    working = true;
    message = null;
    _notify();
    try {
      return await action();
    } catch (e) {
      message = _error(e, failure);
      return null;
    } finally {
      working = false;
      _notify();
    }
  }

  Future<ServiceReport?> report(int id, int submission) =>
      _run(() => _repo.report(id, submission), 'Servis raporu açılamadı.');
  Future<TaskDetail?> revise(int id, bool started) =>
      _run(() => _repo.revise(id, started), 'Revizyon başlatılamadı.');
  Future<void> download(int id, int submission, String decision) async {
    final saved = await _run(
      () => _repo.download(id, submission, decision),
      'PDF dosyası indirilemedi.',
    );
    if (saved == true) {
      message = 'PDF kaydedildi.';
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
