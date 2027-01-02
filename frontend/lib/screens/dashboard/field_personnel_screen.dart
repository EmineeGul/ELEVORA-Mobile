import 'dart:async';

import 'package:flutter/material.dart';
import '../../repositories/performance_repository.dart';
import 'performance_screen.dart';
import '../tasks/approval_history_screen.dart';

import '../../core/constants/mobile_role.dart';
import '../../core/errors/auth_failure.dart';
import '../../models/task_list.dart';
import '../../providers/customer_detail_provider.dart';
import '../../models/task_detail.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/task_list_provider.dart';
import '../../providers/task_detail_provider.dart';
import '../../repositories/dashboard_repository.dart';
import '../../repositories/task_repository.dart';
import 'qr_scan_screen.dart';
import '../../repositories/task_detail_repository.dart';
import '../../widgets/app_shell.dart';
import 'calendar_screen.dart';
import 'customers_screen.dart';
import 'customer_detail_screen.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'notifications_screen.dart';
import '../../repositories/notification_repository.dart';
import '../tasks/task_list_screen.dart';
import '../tasks/task_detail_screen.dart';
import '../tasks/maintenance_screen.dart';
import '../tasks/fault_service_screen.dart';
import '../../repositories/fault_service_repository.dart';
import '../../repositories/maintenance_repository.dart';

class FieldPersonnelScreen extends StatefulWidget {
  const FieldPersonnelScreen({
    super.key,
    required this.auth,
    required this.repository,
    required this.taskRepository,
    required this.taskDetailRepository,
    this.notifications,
    this.performance,
  });
  final PerformanceRepository? performance;
  final AuthProvider auth;
  final NotificationRepository? notifications;
  final DashboardRepository repository;
  final TaskRepository taskRepository;
  final TaskDetailRepository taskDetailRepository;

  @override
  State<FieldPersonnelScreen> createState() => _FieldPersonnelScreenState();
}

class _FieldPersonnelScreenState extends State<FieldPersonnelScreen> with WidgetsBindingObserver {
  late final DashboardProvider _dashboard;
  late final int _dashboardSession;
  late final (int?, int?) _performanceOwner;
  Timer? _dashboardTimer;
  late final TaskListProvider _tasks;
  late final CustomerProvider _customers;
  AppTab _tab = AppTab.home;
  bool _tasksOpened = false;
  int? _notificationUnread;
  Object? _summaryAtRead, _tasksAtRead, _detailAtRead;

  void _updateUnread(int count) {
    if (!mounted || _endingSession) return;
    setState(() {
      _notificationUnread = count;
      _summaryAtRead = _dashboard.summary;
      _tasksAtRead = _tasks.page;
      _detailAtRead = _detail?.data;
    });
  }

  int? get _currentUnread {
    if (_dashboard.summary != null && !identical(_dashboard.summary, _summaryAtRead)) return null;
    if (_tab == AppTab.tasks && _tasks.page != null && !identical(_tasks.page, _tasksAtRead)) return null;
    if (_detail?.data != null && !identical(_detail?.data, _detailAtRead)) return null;
    return _notificationUnread;
  }
  bool _endingSession = false;
  TaskDetailProvider? _detail;
  CustomerDetailProvider? _customerDetail;
  bool _scanning = false;

  void _openCustomer(int customerId, {int? elevatorId}) {
    FocusScope.of(context).unfocus();
    _customerDetail?.dispose();
    final detail = CustomerDetailProvider(widget.taskRepository, customerId,
        resources: widget.taskDetailRepository, initialElevatorId: elevatorId);
    detail.addListener(() {
      if (detail.failure == AuthFailure.invalidCredentials) _endSession();
    });
    setState(() {
      _scanning = false;
      _customerDetail = detail;
    });
    detail.load();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _dashboardSession = widget.auth.sessionVersion;
    _performanceOwner = (widget.auth.profile?.organizationId, widget.auth.profile?.userId);
    _dashboard = DashboardProvider(widget.repository)
      ..addListener(_dashboardUpdated);
    _tasks = TaskListProvider(widget.taskRepository)
      ..addListener(_tasksUpdated);
    _customers = CustomerProvider(widget.taskRepository)
      ..addListener(() {
        if (_customers.failure == AuthFailure.invalidCredentials ||
            _customers.alertsFailure == AuthFailure.invalidCredentials) {
          _endSession();
        }
      });
    if (widget.auth.profile?.role == MobileRole.fieldPersonnel) {
      _dashboard.load();
      _dashboardTimer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => _refreshHome(),
      );
    }
  }

  void _refreshHome() {
    if (!mounted || _endingSession || _tab != AppTab.home ||
        _detail != null || _customerDetail != null ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _dashboard.load();
  }

  void _dashboardUpdated() {
    if (!_endingSession && _dashboard.failure == null &&
        widget.auth.sessionVersion == _dashboardSession) {
      widget.auth.observeUnread(_dashboard.summary?.latestUnread);
    }
    if (_dashboard.failure == AuthFailure.invalidCredentials) {
      _endSession();
    }
  }

  Future<void> _endSession({bool passwordChanged = false}) async {
    if (_endingSession) return;
    _endingSession = true;
    await widget.auth.logout();
    if (!mounted) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    navigator.popUntil((route) => route.isFirst);
    if (widget.auth.failure case final failure?) {
      messenger.showSnackBar(SnackBar(
        content: Text(failure == AuthFailure.logoutUnconfirmed
            ? failure.message : AuthFailure.logoutStorage.message),
      ));
    } else if (passwordChanged) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Şifreniz değiştirildi. Yeni şifrenizle giriş yapın.'),
      ));
    }
  }

  void _tasksUpdated() {
    if (_tasks.failure == AuthFailure.invalidCredentials ||
        _tasks.nextFailure == AuthFailure.invalidCredentials) {
      _endSession();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshHome();
    if (state == AppLifecycleState.resumed && _tab == AppTab.settings) {
      widget.auth.refreshDeviceStatus();
    }
  }

  @override
  void dispose() {
    _dashboardTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _detail?.dispose();
    _tasks.dispose();
    _customers.dispose();
    _customerDetail?.dispose();
    _dashboard.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences({bool force = false}) async {
    try {
      await widget.auth.loadPreferences(force: force);
    } on AuthFailure catch (failure) {
      if (mounted && failure == AuthFailure.invalidCredentials) await _endSession();
    }
  }

  Future<void> _loadProfile({bool force = false, bool connectionOnly = false}) async {
    await Future.wait([
      widget.auth.refreshDeviceStatus(),
      widget.auth.loadProfile(force: force),
      if (!connectionOnly) _loadPreferences(force: force),
    ]);
    if (!mounted) return;
    final failure = widget.auth.profileFailure;
    if (failure == AuthFailure.invalidCredentials) {
      await _endSession();
    }
  }

  void _select(AppTab tab, {TaskFilter? filter, int? customerId}) {
    if (_detail?.starting == true) return;
    _closeDetail(closeCustomer: true);
    setState(() => _tab = tab);
    if (tab == AppTab.home) _refreshHome();
    if (tab == AppTab.settings) _loadProfile();
    if (tab == AppTab.customers) _customers.load();
    if (tab != AppTab.tasks) return;
    if (filter == null && customerId == null && _tasksOpened) return;
    _tasksOpened = true;
    final values = switch (filter) {
      TaskFilter.today => {'range': 'today', 'dashboardToday': 'true'},
      TaskFilter.summary => {'range': 'dashboardSummary', 'dashboardToday': 'true'},
      TaskFilter.pending => {
        'range': 'dashboardSummary',
        'dashboardToday': 'true',
        'status': 'dashboardPending',
      },
      TaskFilter.inProgress => {
        'range': 'dashboardSummary',
        'dashboardToday': 'true',
        'status': 'inProgress',
      },
      TaskFilter.completed => {
        'range': 'dashboardSummary',
        'dashboardToday': 'true',
        'status': 'completed',
      },
      TaskFilter.urgent => {'urgent': 'true'},
      _ => <String, String>{},
    };
    if (customerId != null) values['customerId'] = '$customerId';
    _tasks.apply(TaskFilters(values), clearSearch: true);
  }

  Future<void> _performance() async {
    final repo = widget.performance;
    final auth = widget.auth;
    bool valid() => mounted && identical(widget.auth, auth) &&
        auth.sessionVersion == _dashboardSession &&
        auth.profile?.role == MobileRole.fieldPersonnel &&
        (auth.profile?.organizationId, auth.profile?.userId) == _performanceOwner;
    if (repo == null || !valid()) return;
    final expired = await Navigator.push<bool>(context, MaterialPageRoute<bool>(
      settings: const RouteSettings(name: 'Performansım'),
      builder: (_) => ListenableBuilder(
        listenable: auth,
        builder: (_, _) => valid()
            ? PerformanceScreen(repo, key: ValueKey((_dashboardSession, _performanceOwner)))
            : Scaffold(appBar: AppBar(), body: const Center(child: Text('Oturum değişti.'))),
      ),
    ));
    if (mounted && expired == true && valid()) await _endSession();
  }

  Future<void> _history() async {
    final repo = widget.taskDetailRepository;
    if (repo is! MobileTaskDetailRepository) return;
    final target = await Navigator.push<Object>(
      context,
      MaterialPageRoute<Object>(
        builder: (_) => ApprovalHistoryScreen(repo.approvals),
      ),
    );
    if (!mounted) return;
    if (target == 'sessionExpired') {
      await _endSession();
      return;
    }
    if (target is AppTab) {
      _select(target);
      return;
    }
    if (target == 'notifications') {
      _openNotifications();
      return;
    }
    if (target is int) {
      _showDetail(target);
      return;
    }
    if (target is TaskDetail) {
      _taskChanged();
      if (target.paused) {
        _showDetail(target.item.task.id);
        return;
      }
      if (target.item.task.type == 'bakim') {
        await _openMaintenance(target);
      } else {
        await _openFaultService(target);
      }
    }
  }

  void _showDetail(int id) {
    if (_detail != null) _closeDetail();
    final detail = TaskDetailProvider(
      id,
      widget.taskDetailRepository,
      _taskChanged,
    );
    detail.addListener(_detailUpdated);
    setState(() => _detail = detail);
    detail.load();
  }

  void _detailUpdated() {
    if (_detail?.sessionExpired == true) {
      _endSession();
    } else {
      setState(() {});
    }
  }

  void _closeDetail({bool closeCustomer = false}) {
    final detail = _detail;
    if (detail?.starting == true || (detail == null && _customerDetail == null)) return;
    final customer = closeCustomer || detail == null ? _customerDetail : null;
    setState(() {
      _detail = null;
      if (customer != null) _customerDetail = null;
    });
    detail?.dispose();
    customer?.dispose();
    if (!closeCustomer) _refreshHome();
  }

  void _taskChanged() {
    _dashboard.reload();
    _customerDetail?.load();
    _customers.reloadAfterMutation();
    if (_tasksOpened) _tasks.reloadAfterMutation();
  }

  Future<void> _openMaintenance(
    TaskDetail detail, {
    bool finish = false,
  }) async {
    final repository = widget.taskDetailRepository;
    if (repository is! MaintenanceRepository) return;
    final destination = await Navigator.of(context).push<Object>(
      MaterialPageRoute<Object>(
        settings: RouteSettings(
          name: 'Bakım İşlemi',
          arguments: detail.item.task.id,
        ),
        builder: (_) => MaintenanceScreen(
          finishOnOpen: finish,
          taskId: detail.item.task.id,
          repository: repository as MaintenanceRepository,
          unread: detail.unread,
        ),
      ),
    );
    if (!mounted) return;
    if (destination == 'sessionExpired') {
      await _endSession();
      return;
    }
    _detail?.load();
    _taskChanged();
    if (destination is AppTab) _select(destination);
    if (destination == 'notifications') _openNotifications();
  }

  Future<void> _openFaultService(
    TaskDetail detail, {
    bool finish = false,
  }) async {
    final repository = widget.taskDetailRepository;
    if (repository is! FaultServiceRepository) return;
    final destination = await Navigator.of(context).push<Object>(
      MaterialPageRoute<Object>(
        builder: (_) => FaultServiceScreen(
          finishOnOpen: finish,
          taskId: detail.item.task.id,
          repository: repository as FaultServiceRepository,
          unread: detail.unread,
          service: detail.item.task.type == 'kontrol',
        ),
      ),
    );
    if (!mounted) return;
    if (destination == 'sessionExpired') {
      await _endSession();
      return;
    }
    _detail?.load();
    _taskChanged();
    if (destination is AppTab) _select(destination);
    if (destination == 'notifications') _openNotifications();
  }

  void _operationStarted(TaskDetail detail) {
    switch (detail.item.task.type) {
      case 'bakim':
        _openMaintenance(detail);
      case 'ariza':
      case 'kontrol':
        _openFaultService(detail);
    }
  }

  void _taskAction(TaskDetail detail) {
    if ((detail.action == TaskAction.report ||
            detail.action == TaskAction.completed) &&
        const {'YEREL_BEKLIYOR', 'YEREL_ONAY'}.contains(detail.item.approval)) {
      _operationStarted(detail);
      return;
    }
    if (const {'ariza', 'kontrol'}.contains(detail.item.task.type) &&
        (detail.action == TaskAction.resume ||
            detail.action == TaskAction.intervention) &&
        widget.taskDetailRepository is FaultServiceRepository) {
      _openFaultService(detail);
      return;
    }
    if (detail.item.task.type == 'bakim' &&
        detail.action == TaskAction.resume &&
        widget.taskDetailRepository is MaintenanceRepository) {
      _openMaintenance(detail);
      return;
    }
    final title = switch (detail.action) {
      TaskAction.resume ||
      TaskAction.intervention ||
      TaskAction.correct => switch (detail.item.task.type) {
        'bakim' => 'Bakım İşlemi',
        'ariza' || 'kontrol' => 'Arıza ve Servis İşlemi',
        _ => 'Görev İşlemi',
      },
      _ => detail.action.label,
    };
    _openPending(title, taskId: detail.item.task.id);
  }

  SettingsScreen _settings({bool notificationsOnly = false}) => SettingsScreen(
      onPerformance: widget.performance == null || notificationsOnly ? null : _performance,
      notificationsOnly: notificationsOnly,
      profile: widget.auth.profile!,
      preferences: widget.auth,
      retryPreferences: () => _loadPreferences(force: true),
      onCheckConnection: () => _loadProfile(force: true, connectionOnly: true),
      loading: widget.auth.profileLoading,
      failed: widget.auth.profileFailure != null,
      onRefresh: () => _loadProfile(force: true),
      onSession: widget.auth.currentSession,
      onChangePassword: (current, next) async {
        await widget.auth.changePassword(current, next);
        if (mounted) await _endSession(passwordChanged: true);
      },
      onLogout: widget.auth.busy ? null : _endSession,
    );

  Future<void> _openPreferences(BuildContext context) async {
    _loadPreferences(force: true);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ListenableBuilder(
        listenable: widget.auth,
        builder: (_, _) {
          if (!mounted || widget.auth.profile == null) return const SizedBox.shrink();
          return PopScope(
            canPop: !widget.auth.savingPreference,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _settings(notificationsOnly: true),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openNotifications() async {
    final destination = await Navigator.of(context).push<Object>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'Bildirimler'),
        builder: (_) => NotificationsScreen(
          tab: _detail == null ? _tab : AppTab.tasks,
          auth: widget.auth,
          repository: widget.notifications,
          onUnread: _updateUnread,
          onPreferences: _openPreferences,
          onExpired: () => _endSession(),
        ),
      ),
    );
    if (!mounted || _endingSession) return;
    if (destination is AppTab) _select(destination);
    if (destination is int && _detail?.starting != true) _showDetail(destination);
    if (destination == null) _refreshHome();
  }

  Future<void> _openPending(String title, {int? taskId}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: title, arguments: taskId),
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: _PendingModule(title),
        ),
      ),
    );
    _refreshHome();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.auth, _dashboard, _tasks]),
    builder: (context, _) {
      final profile = widget.auth.profile;
      if (profile == null || profile.role != MobileRole.fieldPersonnel) {
        return const Scaffold(
          body: Center(child: Text('Oturumunuz sona erdi.')),
        );
      }
      final repository = widget.taskRepository;
      final scan = repository is MobileTaskRepository
          ? () => setState(() => _scanning = true)
          : null;
      if (_scanning && repository is MobileTaskRepository) {
        return QrScanScreen(
          key: ValueKey(widget.auth.sessionVersion),
          repository: repository,
          onClose: () => setState(() => _scanning = false),
          onExpired: () => _endSession(),
          onResolved: (customer, elevator) => _openCustomer(customer, elevatorId: elevator),
          onTask: (id) {
            setState(() => _scanning = false);
            _showDetail(id);
          },
        );
      }
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _closeDetail();
        },
        child: AppShell(
          tab: _detail == null ? _tab : AppTab.tasks,
          onSelected: _select,
          appBar: ElevoraAppBar(
            unread:
                _currentUnread ??
                _detail?.data?.unread ??
                (_tab == AppTab.tasks ? _tasks.page?.unread : null) ??
                _dashboard.summary?.unread ??
                0,
            onNotifications: _openNotifications,
            title: _detail != null || _customerDetail == null ? 'Görev Detayı' : 'Müşteri Detayı',
            onBack: _detail == null && _customerDetail == null ? null : _closeDetail,
          ),
          detail: _detail == null
              ? _customerDetail == null
                  ? null
                  : CustomerDetailScreen(
                      key: ValueKey(_customerDetail!.customerId),
                      provider: _customerDetail!,
                      onTask: _showDetail,
                    )
              : TaskDetailScreen(
                  key: ValueKey(_detail!.id),
                  provider: _detail!,
                  onAction: _taskAction,
                  onFinish: (detail) => detail.item.task.type == 'bakim'
                      ? _openMaintenance(detail, finish: true)
                      : _openFaultService(detail, finish: true),
                  onStarted: _operationStarted,
                  onReference: (title, id) => _openPending(title, taskId: id),
                ),
          pages: [
            DashboardScreen(
              onPerformance: widget.performance == null ? null : _performance,
              onScan: scan,
              profile: profile,
              dashboard: _dashboard,
              onTasks: (filter) => _select(AppTab.tasks, filter: filter),
              onTask: _showDetail,
              onCalendar: () => _select(AppTab.calendar),
              onCustomers: () => _select(AppTab.customers),
              onHistory: () => _openPending('İşlem Geçmişi'),
            ),
            TaskListScreen(
              tasks: _tasks,
              onTask: _showDetail,
              onHistory:
                  widget.taskDetailRepository is MobileTaskDetailRepository
                  ? _history
                  : null,
            ),
            CalendarScreen(
              repository: widget.taskRepository,
              onTask: _showDetail,
              active: _tab == AppTab.calendar,
            ),
            CustomersScreen(
              onScan: scan,
              provider: _customers,
              onDetails: (customer) => _openCustomer(customer.customerId),
              onTask: _showDetail,
              onTasks: (id) => _select(AppTab.tasks, customerId: id),
            ),
            _settings(),
          ],
        ),
      );
    },
  );
}

class _PendingModule extends StatelessWidget {
  const _PendingModule(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text(
            'Bu ekran geliştirme aşamasında.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
