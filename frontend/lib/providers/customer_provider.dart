import 'package:flutter/foundation.dart';

import '../core/errors/auth_failure.dart';
import '../core/utils/turkish_search.dart';
import '../models/calendar_item.dart';
import '../models/customer_summary.dart';
import '../repositories/task_repository.dart';

enum CustomerFilter { all, active, maintenance, faults }
enum CustomerSort { name, maintenance, active }

class CustomerProvider extends ChangeNotifier {
  CustomerProvider(this._repository);

  final TaskRepository _repository;
  List<CustomerSummary>? _customers;
  List<CustomerSummary> get customers => _customers ?? const [];
  String _query = '';
  CustomerFilter filter = CustomerFilter.all;
  CustomerSort sort = CustomerSort.name;
  List<CustomerSummary> visible = const [];
  List<CalendarItem> urgentFaults = const [];
  bool alertsLoading = false;
  AuthFailure? alertsFailure;

  void search(String text) {
    _query = text;
    _updateVisible();
    notifyListeners();
  }

  void apply(CustomerFilter selection, CustomerSort order) {
    filter = selection;
    sort = order;
    _updateVisible();
    notifyListeners();
  }

  void _updateVisible() {
    final key = turkishSearchKey(_query);
    visible = customers.where((customer) {
      if (key.isNotEmpty && ![
        customer.name, customer.code, customer.customerId.toString(),
      ].whereType<String>().any((value) => turkishSearchKey(value).contains(key))) {
        return false;
      }
      return switch (filter) {
        CustomerFilter.all => true,
        CustomerFilter.active => (customer.activeTaskCount ?? 0) > 0,
        CustomerFilter.maintenance => customer.nextMaintenanceAt != null,
        CustomerFilter.faults => (customer.openFaultCount ?? 0) > 0,
      };
    }).toList()..sort((a, b) {
      final comparison = switch (sort) {
        CustomerSort.name => _compareNames(a, b),
        CustomerSort.maintenance => _compareDates(a.nextMaintenanceAt, b.nextMaintenanceAt),
        CustomerSort.active => (b.activeTaskCount ?? -1).compareTo(a.activeTaskCount ?? -1),
      };
      return comparison == 0 ? a.customerId.compareTo(b.customerId) : comparison;
    });
  }

  String get query => _query;

  int _compareNames(CustomerSummary a, CustomerSummary b) {
    if ((a.name ?? '').isEmpty && (b.name ?? '').isEmpty) {
      return a.customerId.compareTo(b.customerId);
    }
    String key(String name) => name.replaceAll('I', 'ı').replaceAll('İ', 'i')
        .toLowerCase().replaceAll('ç', 'c~').replaceAll('ğ', 'g~')
        .replaceAll('ı', 'h~').replaceAll('ö', 'o~').replaceAll('ş', 's~')
        .replaceAll('ü', 'u~');
    return key(a.displayName).compareTo(key(b.displayName));
  }

  int _compareDates(DateTime? a, DateTime? b) {
    if (a == null) return b == null ? 0 : 1;
    return b == null ? -1 : a.compareTo(b);
  }

  Future<void> loadAlerts() async {
    if (alertsLoading || _disposed || customers.isEmpty) return;
    alertsLoading = true;
    alertsFailure = null;
    notifyListeners();
    try {
      final items = await (_repository as CalendarRepository).calendarItems();
      if (_disposed) return;
      final ids = customers.map((customer) => customer.customerId).toSet();
      final seen = <int>{};
      urgentFaults = items.where((item) =>
          item.urgent && item.type == 'ariza' && ids.contains(item.customerId) &&
          (item.priority == 'kritik' || item.priority == 'yuksek') &&
          !const {'tamamlandi', 'kapatildi', 'iptal_edildi'}.contains(item.status) &&
          seen.add(item.id)).toList();
    } catch (error) {
      alertsFailure = error is AuthFailure ? error : AuthFailure.unexpected;
    } finally {
      alertsLoading = false;
      if (!_disposed) notifyListeners();
    }
  }
  int? get customerCount => _customers?.length;
  int? get elevatorCount {
    if (_customers == null) return null;
    return customers.isEmpty ? 0 : customers.first.totalElevatorCount;
  }

  int? get activeTaskCount => _sum((customer) => customer.activeTaskCount);
  int? get openFaultCount => _sum((customer) => customer.openFaultCount);

  int? _sum(int? Function(CustomerSummary) read) {
    if (_customers == null) return null;
    var total = 0;
    for (final customer in customers) {
      final value = read(customer);
      if (value == null) return null;
      total += value;
    }
    return total;
  }
  AuthFailure? failure;
  bool loading = false;
  bool _disposed = false;

  Future<void> reloadAfterMutation() async {
    if (_customers == null || loading || alertsLoading || _disposed) return;
    _customers = null;
    urgentFaults = const [];
    alertsFailure = null;
    await load();
  }

  Future<void> load() async {
    if (_disposed || loading || _customers != null) return;
    loading = true;
    failure = null;
    notifyListeners();
    try {
      final result = await (_repository as CustomerRepository).customerSummaries();
      if (_disposed) return;
      _customers = {
        for (final customer in result) customer.customerId: customer,
      }.values.toList(growable: false);
      _updateVisible();
      await loadAlerts();
    } catch (error) {
      if (_disposed) return;
      failure = error is AuthFailure ? error : AuthFailure.unexpected;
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
