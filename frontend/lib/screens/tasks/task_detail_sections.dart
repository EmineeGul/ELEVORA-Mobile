import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/task_detail.dart';
import '../../providers/task_detail_provider.dart';
import '../../widgets/dashboard_cards.dart';
import '../../widgets/dashboard_task_cards.dart';
import '../../widgets/task_presentation.dart';

class TaskDetailSummary extends StatelessWidget {
  const TaskDetailSummary(this.detail, {super.key});
  final TaskDetail detail;

  @override
  Widget build(BuildContext context) {
    final item = detail.item;
    final task = item.task;
    final total = item.checklistTotal ?? 0;
    final answered = item.answered ?? 0;
    return DashboardCard(
      outlined: true,
      urgent: task.priority == 'kritik',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DashboardIcon(
                taskTypeIcon(task.type),
                task.priority == 'kritik' || task.priority == 'yuksek'
                    ? taskPriorityColor(task.priority)
                    : AppColors.teal,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      task.number,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    Text(taskTypes[task.type] ?? 'Görev'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              DashboardTag(
                taskStatusLabels[task.status] ?? 'Durum',
                taskStatusColor(task.status),
              ),
              DashboardTag(
                taskPriorities[task.priority] ?? 'Öncelik',
                taskPriorityColor(task.priority),
              ),
              if (item.overdue) const DashboardTag('Gecikti', AppColors.error),
            ],
          ),
          if (detail.technician case final technician?
              when technician.isNotEmpty)
            _InfoRow(Icons.person_outline, 'Atanan teknisyen', technician),
          if (total > 0) ...[
            const Divider(height: 24),
            Text('Görev İlerlemesi • %${(answered * 100 / total).round()}'),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: answered / total,
              color: AppColors.teal,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 6),
            Text('$total kontrol maddesinden $answered tanesi tamamlandı.'),
          ],
        ],
      ),
    );
  }
}

class TaskDetailSections extends StatelessWidget {
  const TaskDetailSections(this.detail, {super.key, required this.onReference});
  final TaskDetail detail;
  final void Function(String, int) onReference;

  @override
  Widget build(BuildContext context) {
    final item = detail.item;
    final task = item.task;
    final planning = detail.planning;
    final r = detail.relations;
    String? clean(String? value) =>
        value == null || value.trim().isEmpty ? null : value.trim();
    final addresses = {
      ?clean(r.customerAddress),
      ?clean(r.elevatorLocationAddress),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (task.description case final description?
            when description.trim().isNotEmpty)
          _Section('Görev Açıklaması', Icons.description_outlined, [
            Text(description),
          ]),
        if (detail.correction case final correction?
            when correction.trim().isNotEmpty)
          _Section('İade Açıklaması', Icons.info_outline, [
            Text(correction, style: const TextStyle(color: AppColors.warning)),
          ]),
        _Section('Planlama Bilgileri', Icons.calendar_month_outlined, [
          if (task.scheduled case final value?)
            _InfoRow(
              Icons.calendar_today_outlined,
              'Planlanan başlangıç',
              formatTaskDate(value),
            ),
          if (item.deadline case final value?)
            _InfoRow(Icons.event_outlined, 'Son tarih', formatTaskDate(value)),
          if (planning.createdAt case final value?)
            _InfoRow(
              Icons.add_circle_outline,
              'Oluşturulma',
              formatTaskDate(value),
            ),
          if (planning.startedAt case final value?)
            _InfoRow(
              Icons.play_circle_outline,
              'Gerçek başlangıç',
              formatTaskDate(value),
            ),
          if (item.completedAt case final value?)
            _InfoRow(
              Icons.check_circle_outline,
              'Gerçek bitiş',
              formatTaskDate(value),
            ),
          if (task.scheduled == null && item.deadline == null)
            const Text('Planlanan tarih bilgisi bulunmuyor.'),
        ]),
        _Section('Müşteri Bilgileri', Icons.people_outline, [
          if (task.customerId case final id?) ...[
            Text(clean(r.customerName) ?? 'Müşteri #$id'),
            TextButton(
              onPressed: () => onReference('Müşteri Detayı', id),
              child: const Text('Müşteri Detayı'),
            ),
          ] else
            const Text('Müşteri bilgisi bulunmuyor.'),
          if (clean(r.customerPhone) case final phone?)
            _InfoRow(Icons.phone_outlined, 'Telefon', phone)
          else
            const Text(
              'Müşteriyi aramak için kayıtlı telefon numarası bulunmuyor.',
            ),
        ]),
        _Section('Asansör Bilgileri', Icons.elevator_outlined, [
          if (task.elevatorId case final id?) ...[
            Text(clean(r.elevatorCode) ?? 'Asansör #$id'),
            if (clean(r.buildingName) case final name?)
              _InfoRow(Icons.apartment, 'Bina', name),
            if (clean(r.brand) case final brand?)
              _InfoRow(Icons.elevator_outlined, 'Marka', brand),
            if (clean(r.model) case final model?)
              _InfoRow(Icons.elevator_outlined, 'Model', model),
            if (detail.maintenancePlanId case final plan?)
              _InfoRow(Icons.build_outlined, 'Bakım planı', '#$plan'),
            TextButton(
              onPressed: () => onReference('Asansör Detayı', id),
              child: const Text('Asansör Detayını Görüntüle'),
            ),
          ] else
            const Text('Asansör bilgisi bulunmuyor.'),
        ]),
        _Section('Adres ve Konum', Icons.location_on_outlined, [
          for (final address in addresses) Text(address),
          if (addresses.isEmpty)
            const Text(
              'Yol tarifi için kayıtlı adres veya koordinat bulunmuyor.',
            ),
        ]),
        if (detail.checklist.isNotEmpty ||
            task.type == 'bakim' ||
            task.type == 'ariza' ||
            task.type == 'kontrol')
          _Section('Yapılacak İşlemler', Icons.fact_check_outlined, [
            if (detail.checklist.isNotEmpty)
              for (final title in detail.checklist)
                _InfoRow(Icons.check_box_outline_blank, title, null)
            else
              Text(switch (task.type) {
                'bakim' =>
                  'Bakım kapsamını değerlendirin ve yapılan işlemleri kaydedin.',
                'ariza' =>
                  'Arızayı değerlendirin ve müdahale sonucunu kaydedin.',
                _ => 'Servis kontrolünü yapın ve kontrol sonucunu kaydedin.',
              }),
          ]),
        if (detail.photos.isNotEmpty)
          _Section('Saha Fotoğrafları', Icons.photo_library_outlined, [
            for (final photo in detail.photos)
              _InfoRow(
                Icons.image_outlined,
                photo.name,
                '${photo.mimeType == 'image/png' ? 'PNG' : 'JPEG'} • ${(photo.bytes / 1024).ceil()} KB',
              ),
            const Text('Fotoğraf ön izlemesi bu aşamada kullanılamıyor.'),
          ]),
      ],
    );
  }
}

class TaskHistorySection extends StatelessWidget {
  const TaskHistorySection(this.provider, {super.key});
  final TaskDetailProvider provider;

  @override
  Widget build(
    BuildContext context,
  ) => _Section('Görev Geçmişi', Icons.history, [
    if (provider.history.isEmpty) const Text('Görev geçmişi bulunmuyor.'),
    for (final entry in provider.history)
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                const Icon(Icons.circle, size: 12, color: AppColors.teal),
                if (entry != provider.history.last)
                  Expanded(child: Container(width: 1, color: AppColors.border)),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(switch (entry.operation) {
                      'GOREV_BASLATILDI' => 'Görev Başlatıldı',
                      'GOREV_IPTAL_EDILDI' =>
                        'Görev CRM üzerinden iptal edildi',
                      'ARA_VERILDI' => 'Ara verildi',
                      'GOREVE_DEVAM_EDILDI' => 'Göreve devam edildi',
                      'ONAYA_GONDERILDI' => 'Yönetici onayına gönderildi',
                      'DUZELTME_ISTENDI' => 'Revizyon istendi',
                      'REVIZYON_BASLATILDI' => 'Revizyona başlandı',
                      'GOREV_ONAYLANDI' => 'Görev onaylandı',
                      _ => 'Görev işlemi',
                    }, style: Theme.of(context).textTheme.titleSmall),
                    Text(formatTaskDate(entry.occurredAt)),
                    if (entry.actor case final actor? when actor.isNotEmpty)
                      Text(actor),
                    if (entry.fromStatus != null || entry.toStatus != null)
                      Text(
                        [
                          taskStatusLabels[entry.fromStatus],
                          taskStatusLabels[entry.toStatus],
                        ].whereType<String>().join(' → '),
                      ),
                    if (entry.description case final description?
                        when description.trim().isNotEmpty)
                      Text(description),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    if (provider.loadingHistory) const LinearProgressIndicator(),
    if (provider.historyFailure != null)
      const Text('Görev geçmişi yüklenemedi.'),
    if (provider.hasMoreHistory && !provider.loadingHistory)
      TextButton(
        onPressed: provider.moreHistory,
        child: Text(
          provider.historyFailure == null ? 'Daha Fazla Göster' : 'Tekrar Dene',
        ),
      ),
  ]);
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.icon, this.children);
  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DashboardCard(
      outlined: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: AppColors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
        if (value != null) ...[
          const SizedBox(width: 8),
          Flexible(child: Text(value!, textAlign: TextAlign.end)),
        ],
      ],
    ),
  );
}
