import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/errors/auth_failure.dart';
import '../../models/auth_models.dart';
import '../../models/dashboard_summary.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/dashboard_cards.dart';
import '../../widgets/dashboard_task_cards.dart';

enum TaskFilter {
  all('Tümü'),
  summary('Toplam Görev'),
  pending('Bekleyen'),
  inProgress('Devam Eden'),
  completed('Tamamlanan'),
  urgent('Acil'),
  today('Bugün');

  const TaskFilter(this.label);
  final String label;
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.profile,
    required this.dashboard,
    required this.onTasks,
    required this.onTask,
    required this.onCalendar,
    required this.onCustomers,
    this.onScan,
    required this.onHistory,
    this.onPerformance,
  });
  final VoidCallback? onPerformance;

  final AuthProfile profile;
  final DashboardProvider dashboard;
  final ValueChanged<TaskFilter> onTasks;
  final ValueChanged<int> onTask;
  final VoidCallback onCalendar, onCustomers, onHistory;
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: dashboard.load,
    child: ListView(
      key: const PageStorageKey('dashboard-scroll'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
      children: [
        _Greeting(profile, dashboard.summary?.date),
        if (onPerformance != null) ...[
          const SizedBox(height: 16),
          DashboardCard(
            onTap: onPerformance,
            backgroundColor: AppColors.navy,
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              textColor: AppColors.white,
              iconColor: AppColors.white,
              leading: Icon(Icons.insights_rounded),
              title: Text('Performansım'),
              trailing: Icon(Icons.chevron_right),
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (dashboard.summary != null && dashboard.failure != null)
          DashboardMessage(
            'Görevler yenilenemedi. Son alınan bilgiler gösteriliyor.',
            retry: dashboard.load,
          ),
        if (dashboard.summary case final summary?)
          ..._sections(summary)
        else if (dashboard.loading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Görevler yükleniyor',
              ),
            ),
          )
        else
          DashboardMessage(switch (dashboard.failure) {
            AuthFailure.timeout =>
              'Görevler yüklenirken bağlantı zaman aşımına uğradı.',
            AuthFailure.connection =>
              'Sunucuya bağlanılamadı. Bağlantınızı kontrol edin.',
            AuthFailure.forbidden =>
              'Görev özetine erişim yetkiniz bulunmuyor.',
            _ => 'Görev özeti yüklenemedi. Lütfen tekrar deneyin.',
          }, retry: dashboard.load),
      ],
    ),
  );

  List<Widget> _sections(DashboardSummary summary) => [
    const Row(
      children: [
        Expanded(child: DashboardSection('Günlük Görev Özeti')),
        SizedBox(width: 8),
        Icon(Icons.today_outlined, size: 14, color: AppColors.muted),
        SizedBox(width: 4),
        Text('Bugün', style: TextStyle(color: AppColors.muted, fontSize: 12)),
      ],
    ),
    const SizedBox(height: 10),
    _Pair(
      DashboardStat(
        'Toplam Görev',
        summary.total,
        Icons.assignment_outlined,
        AppColors.navy,
        () => onTasks(TaskFilter.summary),
      ),
      DashboardStat(
        'Bekleyen',
        summary.pending,
        Icons.schedule,
        AppColors.warning,
        () => onTasks(TaskFilter.pending),
      ),
    ),
    const SizedBox(height: 10),
    _Pair(
      DashboardStat(
        'Devam Eden',
        summary.inProgress,
        Icons.build_outlined,
        AppColors.info,
        () => onTasks(TaskFilter.inProgress),
      ),
      DashboardStat(
        'Tamamlanan',
        summary.completed,
        Icons.check_circle_outline,
        AppColors.success,
        () => onTasks(TaskFilter.completed),
      ),
    ),
    const SizedBox(height: 10),
    DashboardProgress(summary),
    const SizedBox(height: 20),
    DashboardSection(
      'Acil Görevler',
      action: 'Tümünü Gör',
      count: summary.urgentCount,
      onTap: () => onTasks(TaskFilter.urgent),
    ),
    if (summary.urgent.isEmpty)
      const DashboardMessage('Acil görev bulunmuyor.'),
    for (final task in summary.urgent)
      _spaced(DashboardTaskCard(task, () => onTask(task.id), urgent: true)),
    const SizedBox(height: 16),
    DashboardSection(
      'Bugünkü Görevler',
      action: 'Tümünü Gör',
      onTap: () => onTasks(TaskFilter.today),
    ),
    if (summary.today.isEmpty)
      const DashboardMessage('Bugün için görev bulunmuyor.'),
    for (final task in summary.today)
      _spaced(DashboardTaskCard(task, () => onTask(task.id))),
    const SizedBox(height: 16),
    DashboardSection(
      'Yaklaşan Görevler',
      action: 'Takvimi Gör',
      onTap: onCalendar,
    ),
    if (summary.maintenance.isEmpty)
      const DashboardMessage('Yaklaşan görev bulunmuyor.'),
    for (final task in summary.maintenance)
      _spaced(DashboardMaintenanceCard(task, () => onTask(task.id))),
    const SizedBox(height: 20),
    const DashboardSection('Hızlı İşlemler'),
    const SizedBox(height: 10),
    _Pair(
      DashboardQuickAction(
        'Görevlerim',
        Icons.assignment_outlined,
        () => onTasks(TaskFilter.all),
      ),
      DashboardQuickAction(
        'Takvimim',
        Icons.calendar_today_outlined,
        onCalendar,
      ),
    ),
    const SizedBox(height: 10),
    _Pair(
      DashboardQuickAction('Müşteriler', Icons.groups_outlined, onCustomers),
      DashboardQuickAction('İşlem Geçmişi', Icons.history, onHistory),
    ),
    if (onScan != null) ...[
      const SizedBox(height: 10),
      DashboardQuickAction('QR Tara', Icons.qr_code_scanner, onScan!),
    ],
  ];

  Widget _spaced(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 8), child: child);
}

class _Pair extends StatelessWidget {
  const _Pair(this.first, this.second);
  final Widget first, second;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: first),
      const SizedBox(width: 10),
      Expanded(child: second),
    ],
  );
}

class _Greeting extends StatelessWidget {
  const _Greeting(this.profile, this.date);
  final AuthProfile profile;
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final today = date ?? DateTime.now();
    final initials = [profile.firstName, profile.lastName]
        .map((name) => name.trim().characters.firstOrNull ?? '')
        .map((initial) => initial == 'i' ? 'İ' : initial.toUpperCase())
        .join();
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Merhaba, ${profile.firstName} ${profile.lastName}',
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Saha Personeli • ${profile.organizationName}',
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                '${today.day} ${turkishMonths[today.month - 1]} ${today.year}, '
                '${turkishDays[today.weekday - 1]}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        CircleAvatar(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.white,
          child: Text(initials, maxLines: 1),
        ),
      ],
    );
  }
}
