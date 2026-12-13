import '../models/dashboard_summary.dart';
import '../services/dashboard_api.dart';

abstract interface class DashboardRepository {
  Future<DashboardSummary> summary();
}

class MobileDashboardRepository implements DashboardRepository {
  const MobileDashboardRepository(this._api, this._authorized);
  final DashboardApi _api;
  final Future<DashboardSummary> Function(
    Future<DashboardSummary> Function(String),
  )
  _authorized;

  @override
  Future<DashboardSummary> summary() => _authorized(_api.summary);
}
