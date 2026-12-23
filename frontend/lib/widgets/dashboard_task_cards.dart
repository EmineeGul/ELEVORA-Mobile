import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/dashboard_summary.dart';
import 'dashboard_cards.dart';

const turkishMonths = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];
const turkishDays = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

const taskTypes = {
  'bakim': 'Bakım',
  'ariza': 'Arıza',
  'kontrol': 'Kontrol',
  'montaj': 'Montaj',
  'muayene': 'Muayene',
  'ziyaret': 'Ziyaret',
  'malzeme': 'Malzeme',
  'idari': 'İdari',
  'diger': 'Diğer',
};
const taskPriorities = {
  'dusuk': 'Düşük',
  'orta': 'Orta',
  'yuksek': 'Yüksek',
  'kritik': 'Kritik',
};
const taskStatusLabels = {
  'acik': 'Açık',
  'atandi': 'Atandı',
  'devam_ediyor': 'Devam Ediyor',
  'sorun_devam_ediyor': 'Sorun Devam Ediyor',
  'onay_bekliyor': 'Yönetici Onayı Bekleniyor',
  'duzeltme_bekliyor': 'Düzeltme Bekliyor',
  'tamamlandi': 'Tamamlandı',
  'kapatildi': 'Kapatıldı',
  'iptal_edildi': 'İptal Edildi',
};

String _time(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

class DashboardTag extends StatelessWidget {
  const DashboardTag(this.text, this.color, {super.key, this.icon});
  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      child: Text.rich(
        TextSpan(
          children: [
            if (icon != null)
              WidgetSpan(child: Icon(icon, color: color, size: 12)),
            TextSpan(text: text),
          ],
        ),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class DashboardTaskCard extends StatelessWidget {
  const DashboardTaskCard(
    this.task,
    this.onTap, {
    super.key,
    this.urgent = false,
  });
  final DashboardTask task;
  final VoidCallback onTap;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final time = task.scheduled;
    final references = [
      if (task.customerId != null) 'Müşteri #${task.customerId}',
      if (task.elevatorId != null) 'Asansör #${task.elevatorId}',
    ];
    return DashboardCard(
      onTap: onTap,
      urgent: urgent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (urgent) ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const DashboardTag(
                  ' Acil',
                  AppColors.error,
                  icon: Icons.warning_amber_rounded,
                ),
                Text(
                  task.number,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              if (!urgent) ...[
                DashboardIcon(switch (task.type) {
                  'bakim' => Icons.build_outlined,
                  'ariza' => Icons.warning_amber_outlined,
                  _ => Icons.fact_check_outlined,
                }, AppColors.teal),
                const SizedBox(width: 9),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      [
                        taskTypes[task.type] ?? task.type,
                        ...references,
                      ].join(' • '),
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (!urgent)
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.muted,
                ),
            ],
          ),
          if (urgent && task.description?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                task.description!,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          if (time != null || !urgent)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                time == null ? 'Planlanmamış' : '◷ ${_time(time)}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              DashboardTag(
                taskStatusLabels[task.status] ?? task.status,
                switch (task.status) {
                  'tamamlandi' || 'kapatildi' => AppColors.success,
                  'devam_ediyor' || 'sorun_devam_ediyor' => AppColors.info,
                  _ => AppColors.warning,
                },
              ),
              DashboardTag(
                'Öncelik: ${taskPriorities[task.priority] ?? task.priority}',
                task.priority == 'kritik' || task.priority == 'yuksek'
                    ? AppColors.error
                    : AppColors.muted,
              ),
            ],
          ),
          if (urgent)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onTap,
                label: const Text('Görevi Görüntüle'),
                icon: const Icon(Icons.arrow_forward, size: 15),
                iconAlignment: IconAlignment.end,
              ),
            ),
        ],
      ),
    );
  }
}

class DashboardMaintenanceCard extends StatelessWidget {
  const DashboardMaintenanceCard(this.task, this.onTap, {super.key});
  final DashboardTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = task.scheduled!;
    return DashboardCard(
      onTap: onTap,
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Text(
                    '${date.day}',
                    style: const TextStyle(
                      fontSize: 19,
                      color: AppColors.navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    turkishMonths[date.month - 1],
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  [
                    if (task.customerId != null) 'Müşteri #${task.customerId}',
                    if (task.elevatorId != null) 'Asansör #${task.elevatorId}',
                    task.type == 'bakim' ? 'Planlı Bakım' : taskTypes[task.type] ?? task.type,
                  ].join(' • '),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                Text(
                  '${turkishDays[date.weekday - 1]}, ${_time(date)}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
        ],
      ),
    );
  }
}
