import '../models/task_list.dart';
import '../models/calendar_task.dart';
import '../models/calendar_stats.dart';
import '../models/calendar_item.dart';
import '../models/customer_summary.dart';
import '../models/customer_detail.dart';
import '../models/elevator_identity.dart';
import '../services/task_api.dart';
import 'auth_repository.dart';

abstract interface class TaskRepository {
  Future<TaskPage> list(Map<String, String> query);
  Future<List<int>> customers(String search);
}

abstract interface class AdminFieldAssignmentRepository {
  Future<TaskPage> assignedFaultOperations(int page);
}

abstract interface class CalendarRepository {
  Future<CalendarStats> calendarStats();
  Future<List<CalendarItem>> calendarItems();
  Future<List<CalendarTask>> calendar(DateTime start, DateTime end);
}

abstract interface class CustomerRepository {
  Future<CustomerDetail?> customerDetail(int customerId);
  Future<List<CustomerSummary>> customerSummaries();
}

class MobileTaskRepository
    implements TaskRepository, AdminFieldAssignmentRepository, CalendarRepository, CustomerRepository {
  const MobileTaskRepository(this._api, this._auth);
  Future<ElevatorIdentity> resolveQr(String code) =>
      _auth.authorized((bearer) => _api.resolveQr(bearer, code));
  final TaskApi _api;
  final SessionAccess _auth;

  @override
  Future<CustomerDetail?> customerDetail(int customerId) =>
      _auth.authorized((bearer) => _api.customerDetail(bearer, customerId));

  @override
  Future<List<CustomerSummary>> customerSummaries() =>
      _auth.authorized(_api.customerSummaries);

  @override
  Future<CalendarStats> calendarStats() => _auth.authorized(_api.calendarStats);

  @override
  Future<List<CalendarItem>> calendarItems() => _auth.authorized(_api.calendarItems);

  @override
  Future<List<CalendarTask>> calendar(DateTime start, DateTime end) =>
      _auth.authorized((bearer) => _api.calendar(bearer, start, end));

  @override
  Future<TaskPage> list(Map<String, String> query) =>
      _auth.authorized((bearer) => _api.list(bearer, query));

  @override
  Future<TaskPage> assignedFaultOperations(int page) =>
      _auth.authorized((bearer) => _api.assignedFaultOperations(bearer, page));

  @override
  Future<List<int>> customers(String search) =>
      _auth.authorized((bearer) => _api.customers(bearer, search));
}
