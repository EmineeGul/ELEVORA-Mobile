import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../models/dashboard_summary.dart';
import '../repositories/dashboard_repository.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._repository);
  final DashboardRepository _repository;

  DashboardSummary? summary;
  AuthFailure? failure;
  bool loading = true;
  bool _disposed = false;
  Future<void>? _request;

  Future<void> load() =>
      _request ??= _load().whenComplete(() => _request = null);

  Future<void> reload() async {
    await _request;
    if (!_disposed) await load();
  }

  Future<void> _load() async {
    loading = true;
    failure = null;
    notifyListeners();
    try {
      summary = await _repository.summary();
    } on AuthFailure catch (error) {
      summary = null;
      failure = error;
    } catch (_) {
      summary = null;
      failure = AuthFailure.unexpected;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
