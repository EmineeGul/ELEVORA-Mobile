import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'core/constants/mobile_role.dart';
import 'core/network/api_client.dart';
import 'core/routes/auth_navigation.dart';
import 'core/storage/secure_store.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/dashboard_repository.dart';
import 'repositories/task_repository.dart';
import 'repositories/task_detail_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/session_verification_screen.dart';
import 'screens/dashboard/field_personnel_screen.dart';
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

class _ElevoraAppState extends State<ElevoraApp> {
  static const _client = ApiClient(AppConfig.backendUrl);
  late final _mobileAuth = MobileAuthRepository(
    const AuthApi(_client),
    const AndroidSecureStore(),
    backendOrigin: AppConfig.backendUrl,
  );
  late final _auth = AuthProvider(widget.repository ?? _mobileAuth);
  MobileAuthRepository get _authorizedRepository =>
      widget.repository is MobileAuthRepository
      ? widget.repository as MobileAuthRepository
      : _mobileAuth;
  late final _tasks =
      widget.taskRepository ??
      MobileTaskRepository(const TaskApi(_client), _authorizedRepository);
  late final _dashboard =
      widget.dashboardRepository ??
      MobileDashboardRepository(
        const DashboardApi(_client),
        _authorizedRepository.authorized,
      );

  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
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
                builder: (_) => switch (role) {
                  MobileRole.fieldPersonnel => FieldPersonnelScreen(
                    auth: _auth,
                    repository: _dashboard,
                    taskRepository: _tasks,
                    taskDetailRepository:
                        widget.taskDetailRepository ??
                        MobileTaskDetailRepository(
                          const TaskApi(_client),
                          _authorizedRepository,
                        ),
                  ),
                  MobileRole.companyAdmin => SessionVerificationScreen(
                    auth: _auth,
                    role: role,
                  ),
                },
              ),
            );
          },
    ),
  );
}
