import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/task_list.dart';
import 'dashboard_cards.dart';
import 'dashboard_task_cards.dart';
import 'task_presentation.dart';

class TaskListCard extends StatelessWidget {
  const TaskListCard(this.item, this.onTap, {super.key});

  final TaskListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final task = item.task;
    final priority = taskPriorityColor(task.priority);
    final status = taskStatusColor(task.status);
    final info = switch ((task.status, item.approval)) {
      ('onay_bekliyor', 'YEREL_BEKLIYOR' || 'CRM_BEKLIYOR') =>
        'İşlem yönetici onayına gönderildi.',
      ('tamamlandi' || 'kapatildi', 'CRM_ONAY' || 'YEREL_ONAY') =>
        'Yönetici tarafından onaylandı.',
      _ => null,
    };
    final total = item.checklistTotal ?? 0;
    final answered = item.answered ?? 0;
    final ratio = total > 0 ? answered / total : 0.0;

    return DashboardCard(
      urgent: task.priority == 'kritik',
      outlined: true,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DashboardTag(
                taskPriorities[task.priority] ?? 'Öncelik',
                priority,
              ),
              Text(task.number, style: Theme.of(context).textTheme.bodySmall),
              DashboardTag(taskStatusLabels[task.status] ?? 'Durum', status),
              if (item.overdue) const DashboardTag('Gecikti', AppColors.error),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DashboardIcon(
                taskTypeIcon(task.type),
                task.priority == 'kritik' || task.priority == 'yuksek'
                    ? priority
                    : AppColors.teal,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (task.customerId != null)
                      Text('Müşteri #${task.customerId}'),
                    if (task.elevatorId != null)
                      Text('Asansör #${task.elevatorId}'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
          if (task.description case final description?
              when description.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (task.scheduled case final scheduled?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Planlanan • ${formatTaskDate(scheduled)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          if (item.deadline case final deadline?)
            Text(
              'Son tarih • ${formatTaskDate(deadline)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (item.completedAt case final completed?)
            Text(
              'Bitiş • ${formatTaskDate(completed)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (total > 0) ...[
            const SizedBox(height: 8),
            Text(
              'Bakım kontrol listesi • $answered/$total • %${(ratio * 100).round()}',
            ),
            const SizedBox(height: 5),
            LinearProgressIndicator(
              value: ratio,
              color: AppColors.teal,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
          if (info != null) ...[
            const SizedBox(height: 8),
            DashboardTag(info, status),
          ],
        ],
      ),
    );
  }
}
