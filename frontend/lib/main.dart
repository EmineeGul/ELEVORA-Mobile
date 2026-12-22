import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_config.dart';
import 'core/constants/mobile_role.dart';
import 'core/errors/auth_failure.dart';
import 'core/network/api_client.dart';
import 'core/routes/auth_navigation.dart';
import 'core/storage/secure_store.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/dashboard_repository.dart';
import 'repositories/notification_repository.dart';
import 'services/notification_api.dart';
import 'repositories/task_repository.dart';
import 'repositories/fault_service_repository.dart';
import 'repositories/task_detail_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/session_verification_screen.dart';
import 'screens/dashboard/field_personnel_screen.dart';
import 'screens/tasks/admin_field_operations_screen.dart';
import 'services/auth_api.dart';
import 'services/dashboard_api.dart';
import 'services/task_api.dart';

void main() => runApp(const ElevoraApp());

class ElevoraApp extends StatefulWidget {
  const ElevoraApp({
    super.key,
    this.repository,
    this.onAuthenticated,
    this.dashboardRepository,
    this.taskRepository,
    this.taskDetailRepository,
  });

  final AuthRepository? repository;
  final DashboardRepository? dashboardRepository;
  final TaskRepository? taskRepository;
  final TaskDetailRepository? taskDetailRepository;
  final AuthenticatedDestination? onAuthenticated;

  @override
  State<ElevoraApp> createState() => _ElevoraAppState();
}

class _ElevoraAppState extends State<ElevoraApp> with WidgetsBindingObserver {
  bool _backgrounded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      _backgrounded = true;
    } else if (state == AppLifecycleState.resumed && _backgrounded) {
      _backgrounded = false;
      _auth.verifyOnResume();
    }
  }

  static const _client = ApiClient(AppConfig.backendUrl);
  late final _mobileAuth = MobileAuthRepository(
    const AuthApi(_client),
    const AndroidSecureStore(),
    backendOrigin: AppConfig.backendUrl,
  );
  final _navigator = GlobalKey<NavigatorState>();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final _auth = AuthProvider(
    widget.repository ?? _mobileAuth,
    onSessionFailure: _showSessionFailure,
  );

  void _showSessionFailure(AuthFailure failure) {
    if (!mounted) return;
    if (failure == AuthFailure.sessionRejected) {
      _navigator.currentState?.popUntil((route) => route.isFirst);
    }
    final version = _auth.sessionVersion;
    _messenger.currentState
      ?..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(failure.message),
        action: _auth.verificationRequired
            ? SnackBarAction(
                label: 'Tekrar Dene',
                onPressed: () {
                  if (mounted && !_backgrounded && version == _auth.sessionVersion &&
                      _auth.verificationRequired) {
                    _auth.verifyOnResume();
                  }
                },
              )
            : null,
      ));
  }

  MobileAuthRepository get _authorizedRepository =>
      widget.repository is MobileAuthRepository
      ? widget.repository as MobileAuthRepository
      : _mobileAuth;
  late final _tasks =
      widget.taskRepository ??
      MobileTaskRepository(const TaskApi(_client), _authorizedRepository);
  late final _taskDetails =
      widget.taskDetailRepository ??
      MobileTaskDetailRepository(const TaskApi(_client), _authorizedRepository);
  late final _adminTaskDetails =
      widget.taskDetailRepository ??
      MobileTaskDetailRepository(
        const TaskApi(_client),
        _authorizedRepository,
        adminFieldOperations: true,
      );
  late final _dashboard =
      widget.dashboardRepository ??
      MobileDashboardRepository(
        const DashboardApi(_client),
        _authorizedRepository.authorized,
      );

  void _openAdminOperations(BuildContext context) {
    final tasks = _tasks;
    final details = _adminTaskDetails;
    if (_auth.profile?.role != MobileRole.companyAdmin ||
        tasks is! AdminFieldAssignmentRepository ||
        details is! FaultServiceRepository) {
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminFieldOperationsScreen(
          auth: _auth,
          assignmentRepository: tasks as AdminFieldAssignmentRepository,
          detailRepository: details,
          faultRepository: details as FaultServiceRepository,
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigator,
    scaffoldMessengerKey: _messenger,
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    title: 'ELEVORA Mobile',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    home: LoginScreen(
      auth: _auth,
      onAuthenticated:
          widget.onAuthenticated ??
          (context, role) {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (destinationContext) => switch (role) {
                  MobileRole.fieldPersonnel => FieldPersonnelScreen(
                    auth: _auth,
                    repository: _dashboard,
                    notifications: NotificationRepository(
                      const NotificationApi(_client), _authorizedRepository,
                    ),
                    taskRepository: _tasks,
                    taskDetailRepository: _taskDetails,
                  ),
                  MobileRole.companyAdmin => SessionVerificationScreen(
                    auth: _auth,
                    role: role,
                    onFieldOperations: () =>
                        _openAdminOperations(destinationContext),
                  ),
                },
              ),
            );
          },
    ),
  );
}
