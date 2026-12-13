import 'package:flutter/material.dart';

import '../../core/constants/mobile_role.dart';
import '../../core/errors/auth_failure.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../repositories/dashboard_repository.dart';
import '../../widgets/app_shell.dart';
import 'dashboard_screen.dart';

class FieldPersonnelScreen extends StatefulWidget {
  const FieldPersonnelScreen({
    super.key,
    required this.auth,
    required this.repository,
  });
  final AuthProvider auth;
  final DashboardRepository repository;

  @override
  State<FieldPersonnelScreen> createState() => _FieldPersonnelScreenState();
}

class _FieldPersonnelScreenState extends State<FieldPersonnelScreen> {
  late final DashboardProvider _dashboard;
  AppTab _tab = AppTab.home;
  TaskFilter _filter = TaskFilter.all;

  @override
  void initState() {
    super.initState();
    _dashboard = DashboardProvider(widget.repository)
      ..addListener(_dashboardUpdated);
    if (widget.auth.profile?.role == MobileRole.fieldPersonnel) {
      _dashboard.load();
    }
  }

  void _dashboardUpdated() {
    if (_dashboard.failure == AuthFailure.invalidCredentials) {
      _endSession();
    }
  }

  Future<void> _endSession() async {
    await widget.auth.logout();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _dashboard.dispose();
    super.dispose();
  }

  void _select(AppTab tab, {TaskFilter filter = TaskFilter.all}) =>
      setState(() {
        _tab = tab;
        _filter = filter;
      });

  void _openPending(String title, {int? taskId}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: title, arguments: taskId),
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: _PendingModule(title),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.auth, _dashboard]),
    builder: (context, _) {
      final profile = widget.auth.profile;
      if (profile == null || profile.role != MobileRole.fieldPersonnel) {
        return const Scaffold(
          body: Center(child: Text('Oturumunuz sona erdi.')),
        );
      }
      return PopScope(
        canPop: false,
        child: AppShell(
          tab: _tab,
          onSelected: _select,
          appBar: ElevoraAppBar(
            unread: _dashboard.summary?.unread ?? 0,
            onNotifications: () => _openPending('Bildirimler'),
          ),
          pages: [
            DashboardScreen(
              profile: profile,
              dashboard: _dashboard,
              onTasks: (filter) => _select(AppTab.tasks, filter: filter),
              onTask: (id) => _openPending('Görev Detayı', taskId: id),
              onCalendar: () => _select(AppTab.calendar),
              onCustomers: () => _select(AppTab.customers),
              onHistory: () => _openPending('İşlem Geçmişi'),
            ),
            _PendingModule(
              'Görevler',
              detail: _filter == TaskFilter.all ? null : _filter.label,
            ),
            const _PendingModule('Takvim'),
            const _PendingModule('Müşteriler'),
            _PendingModule(
              'Ayarlar',
              action: FilledButton(
                onPressed: widget.auth.busy ? null : _endSession,
                child: const Text('Çıkış yap'),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _PendingModule extends StatelessWidget {
  const _PendingModule(this.title, {this.detail, this.action});
  final String title;
  final String? detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (detail != null) Text(detail!),
          const SizedBox(height: 8),
          const Text(
            'Bu ekran geliştirme aşamasında.',
            textAlign: TextAlign.center,
          ),
          if (action != null)
            Padding(padding: const EdgeInsets.only(top: 20), child: action),
        ],
      ),
    ),
  );
}
