import 'package:flutter/foundation.dart';
import '../core/errors/auth_failure.dart';
import '../models/performance.dart';
import '../repositories/performance_repository.dart';

class PerformanceProvider extends ChangeNotifier {
  PerformanceProvider(this._repository);
  final PerformanceRepository _repository;
  int _request = 0;
  String period = 'week';
  DateTime date = DateTime.now();
  PersonalPerformance? data;
  String? error;
  bool expired = false;

  Future<void> load({String? selected, DateTime? anchor}) async {
    final id = ++_request;
    period = selected ?? period;
    date = anchor ?? date;
    data = null;
    error = null;
    notifyListeners();
    try {
      final snapshot = await _repository.fetch(period, date);
      if (id != _request) return;
      data = snapshot;
    } catch (failure) {
      if (id != _request) return;
      expired = failure == AuthFailure.sessionRejected;
      error = failure == AuthFailure.forbidden
          ? 'Performans bilgilerine erişim izniniz yok.'
          : 'Performans bilgileri alınamadı.';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _request++;
    super.dispose();
  }
}
