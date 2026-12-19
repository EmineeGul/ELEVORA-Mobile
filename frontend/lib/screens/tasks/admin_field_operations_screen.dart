import 'package:flutter/material.dart';
import 'approval_history_screen.dart';

import '../../core/constants/mobile_role.dart';
import '../../core/errors/auth_failure.dart';
import '../../models/task_detail.dart';
import '../../models/task_list.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_detail_provider.dart';
import '../../repositories/fault_service_repository.dart';
import '../../repositories/task_detail_repository.dart';
import '../../repositories/task_repository.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/dashboard_task_cards.dart';
import 'fault_service_screen.dart';
import 'task_detail_screen.dart';

class AdminFieldOperationsScreen extends StatefulWidget {
  const AdminFieldOperationsScreen({
    super.key,
    required this.auth,
    required this.assignmentRepository,
    required this.detailRepository,
    required this.faultRepository,
  });

  final AuthProvider auth;
  final AdminFieldAssignmentRepository assignmentRepository;
  final TaskDetailRepository detailRepository;
  final FaultServiceRepository faultRepository;

  @override
  State<AdminFieldOperationsScreen> createState() =>
      _AdminFieldOperationsScreenState();
}

class _AdminFieldOperationsScreenState
    extends State<AdminFieldOperationsScreen> {
  late Future<TaskPage> _assignments;
  TaskDetailProvider? _detail;
  int _page = 0;
  bool _operationOpen = false;
  bool _endingSession = false;

  @override
  void initState() {
    super.initState();
    _assignments = _load(0);
  }

  Future<TaskPage> _load(int page) async {
    if (widget.auth.profile?.role != MobileRole.companyAdmin) {
      throw AuthFailure.forbidden;
    }
    try {
      return await widget.assignmentRepository.assignedFaultOperations(page);
    } on AuthFailure catch (failure) {
      if (failure == AuthFailure.invalidCredentials) await _endSession();
      rethrow;
    }
  }

  Future<void> _endSession() async {
    if (!mounted || _endingSession) return;
    _endingSession = true;
    await widget.auth.logout();
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _selectPage(int page) => setState(() {
    _page = page;
    _assignments = _load(page);
  });

  Future<void> _history() async {
    final repo = widget.detailRepository;
    if (repo is! MobileTaskDetailRepository) return;
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute<Object>(
        builder: (_) => ApprovalHistoryScreen(repo.approvals),
      ),
    );
    if (!mounted) return;
    if (result == 'sessionExpired') {
      await _endSession();
      return;
    }
    if (result is int) {
      _showDetail(result);
      return;
    }
    if (result is TaskDetail) {
      if (result.paused) {
        _showDetail(result.item.task.id);
      } else {
        await _openOperation(result);
      }
    } else if (result == 'notifications') {
      _showUnavailable();
    } else if (result is AppTab && result != AppTab.tasks) {
      Navigator.pop(context);
    }
  }

  void _showDetail(int id) {
    final provider = TaskDetailProvider(
      id,
      widget.detailRepository,
      () => _selectPage(_page),
    );
    setState(() => _detail = provider);
    provider.addListener(_detailUpdated);
    provider.load();
  }

  void _detailUpdated() {
    if (_detail?.sessionExpired == true) {
      _endSession();
    } else {
      setState(() {});
    }
  }

  void _closeDetail() {
    if (_detail?.starting == true) return;
    final old = _detail;
    setState(() => _detail = null);
    old?.dispose();
  }

  Future<void> _openOperation(TaskDetail detail, {bool finish = false}) async {
    if (_operationOpen ||
        widget.auth.profile?.role != MobileRole.companyAdmin ||
        !const {'ariza', 'kontrol'}.contains(detail.item.task.type)) {
      return;
    }
    final submitted =
        (detail.action == TaskAction.report ||
            detail.action == TaskAction.completed) &&
        const {'YEREL_BEKLIYOR', 'YEREL_ONAY'}.contains(detail.item.approval);
    if (!submitted &&
        detail.action != TaskAction.resume &&
        detail.action != TaskAction.intervention) {
      _showUnavailable();
      return;
    }
    _operationOpen = true;
    try {
      final destination = await Navigator.of(context).push<Object>(
        MaterialPageRoute<Object>(
          builder: (_) => FaultServiceScreen(
            finishOnOpen: finish,
            taskId: detail.item.task.id,
            repository: widget.faultRepository,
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
      if (destination is AppTab) {
        _closeDetail();
        if (destination != AppTab.tasks) {
          Navigator.of(context).pop();
          return;
        }
      } else if (destination == 'notifications') {
        _showUnavailable();
      }
      _detail?.load();
      _selectPage(_page);
    } finally {
      _operationOpen = false;
    }
  }

  void _showUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bu işlem henüz kullanılamıyor.')),
    );
  }

  @override
  void dispose() {
    _detail?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.auth,
    builder: (context, _) {
      final admin = widget.auth.profile?.role == MobileRole.companyAdmin;
      final detail = _detail;
      return PopScope(
        canPop: detail == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && detail != null) _closeDetail();
        },
        child: Scaffold(
          appBar: detail == null
              ? AppBar(title: const Text('Atanmış arıza ve servis görevlerim'))
              : ElevoraAppBar(
                  unread: detail.data?.unread ?? 0,
                  onNotifications: _showUnavailable,
                  onBack: _closeDetail,
                ),
          body: !admin
              ? const Center(
                  child: Text('Bu ekrana erişim yetkiniz bulunmamaktadır.'),
                )
              : detail == null
              ? _buildAssignments()
              : TaskDetailScreen(
                  provider: detail,
                  onAction: _openOperation,
                  onFinish: (detail) => _openOperation(detail, finish: true),
                  onStarted: _openOperation,
                  onReference: (_, _) => _showUnavailable(),
                ),
        ),
      );
    },
  );

  Widget _buildAssignments() => FutureBuilder<TaskPage>(
    future: _assignments,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      final page = snapshot.data;
      if (page == null) {
        final error = snapshot.error;
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error is AuthFailure ? error.message : 'Görevler yüklenemedi.',
              ),
              TextButton(
                onPressed: () => _selectPage(_page),
                child: const Text('Tekrar Dene'),
              ),
            ],
          ),
        );
      }
      return ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (widget.detailRepository is MobileTaskDetailRepository)
            HistoryLink(_history),
          if (page.items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Atanmış arıza veya servis görevi bulunmuyor.'),
            ),
          for (final item in page.items)
            Card(
              child: ListTile(
                title: Text(item.task.title),
                subtitle: Text(
                  '${item.task.number} · ${taskStatusLabels[item.task.status] ?? item.task.status}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showDetail(item.task.id),
              ),
            ),
          Wrap(
            spacing: 8,
            children: [
              if (page.page > 0)
                OutlinedButton(
                  onPressed: () => _selectPage(page.page - 1),
                  child: const Text('Önceki'),
                ),
              if (page.hasNext)
                OutlinedButton(
                  onPressed: () => _selectPage(page.page + 1),
                  child: const Text('Sonraki'),
                ),
            ],
          ),
        ],
      );
    },
  );
}
