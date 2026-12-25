import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/notification_page.dart';
import 'dashboard_cards.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard(this.item, {
    super.key, required this.saving, required this.onRead, required this.onOpen,
  });
  final bool saving;
  final VoidCallback? onOpen;
  final ValueChanged<bool>? onRead;
  final NotificationItem item;

  static (IconData, Color, String) styleFor(String type) => switch (type) {
      'GOREV_ATAMA' => (Icons.assignment_ind_outlined, AppColors.info, 'Görev Ataması'),
      'GOREV_DEGISIKLIK' => (Icons.edit_calendar, AppColors.teal, 'Görev Değişikliği'),
      'BAKIM_HATIRLATMA' => (Icons.build_outlined, AppColors.teal, 'Bakım'),
      'ARIZA' => (Icons.warning_amber, AppColors.error, 'Arıza'),
      'ONAY_BEKLIYOR' => (Icons.hourglass_top, AppColors.warning, 'Onay Bekliyor'),
      'ONAY_SONUCU' => (Icons.check_circle_outline, AppColors.success, 'Onay Sonucu'),
      'DUZELTME' => (Icons.edit_note, AppColors.warning, 'Düzeltme'),
      _ => (Icons.notifications_none, AppColors.navy, 'Bildirim'),
    };

  @override
  Widget build(BuildContext context) {
    final (icon, color, category) = styleFor(item.type);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DashboardCard(
        onTap: onOpen,
        urgent: item.urgent == true,
        backgroundColor: item.read ? AppColors.white :
            Color.alphaBlend(AppColors.teal.withValues(alpha: .10), AppColors.white),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            DashboardIcon(icon, color),
            const SizedBox(width: 10),
            Expanded(child: Wrap(spacing: 8, runSpacing: 4, children: [
              Text(category, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
              if (item.urgent == true)
                _label('Acil', Icons.warning_amber_rounded, AppColors.error),
              if (item.actionRequired == true)
                _label(item.type == 'DUZELTME' ? 'Düzeltme Bekliyor' : 'İşlem Gerektiriyor',
                    Icons.assignment_late_outlined, AppColors.warning),
            ])),
            if (!item.read) const Icon(Icons.circle, size: 9,
                semanticLabel: 'Okunmamış', color: AppColors.teal),
            if (saving)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else
              PopupMenuButton<bool>(
                tooltip: 'Bildirim işlemleri',
                icon: const Icon(Icons.more_vert),
                enabled: onRead != null,
                onSelected: onRead,
                itemBuilder: (_) => [
                  PopupMenuItem(value: true, enabled: !item.read,
                    child: const Text('Okundu Olarak İşaretle')),
                  PopupMenuItem(value: false, enabled: item.read,
                    child: const Text('Okunmadı Olarak İşaretle')),
                  const PopupMenuDivider(),
                  const PopupMenuItem<bool>(
                    enabled: false,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      enabled: false,
                      title: Text('Bildirimi Arşivle'),
                      subtitle: Text('Mevcut sistem arşivlemeyi desteklemiyor.'),
                    ),
                  ),
                ],
              ),
          ]),
          const SizedBox(height: 8),
          Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.navy, fontSize: 16,
              fontWeight: item.read ? FontWeight.w500 : FontWeight.bold)),
          const SizedBox(height: 4),
          Text(item.message, maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 10),
          Text(item.timestamp, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        ]),
      ),
    );
  }

  Widget _label(String text, IconData icon, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(8)),
    child: Wrap(spacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Icon(icon, size: 15, color: color),
      Text(text, style: TextStyle(color: color, fontSize: 12)),
    ]),
  );
}

class NotificationDetailDialog extends StatelessWidget {
  const NotificationDetailDialog({super.key, required this.item, required this.read});

  final NotificationItem item;
  final Future<bool> read;

  @override
  Widget build(BuildContext context) {
    final (icon, color, category) = NotificationCard.styleFor(item.type);
    final priority = switch (item.priority) {
      'kritik' => 'Kritik',
      'yuksek' => 'Yüksek',
      'orta' => 'Orta',
      'dusuk' => 'Düşük',
      _ => 'Bilinmiyor',
    };
    final task = item.taskId;
    final action = switch (item.actionRequired) {
      true => 'İşlem gerekiyor',
      false => 'İşlem gerekmiyor',
      null => 'İşlem gereksinimi bilinmiyor',
    };
    return AlertDialog(
      scrollable: true,
      title: Row(children: [
        DashboardIcon(icon, color),
        const SizedBox(width: 10),
        Expanded(child: Text(category, style: const TextStyle(fontSize: 17))),
      ]),
      content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold,
            fontSize: 17, color: AppColors.navy)),
        const SizedBox(height: 8),
        SelectableText(item.message),
        const Divider(height: 28),
        Text(item.timestamp),
        Text('Öncelik • $priority'),
        Text(action),
        FutureBuilder<bool>(
          future: read,
          initialData: item.read ? true : null,
          builder: (_, state) => Text(
            state.data == true ? 'Okundu' :
            state.connectionState == ConnectionState.done
                ? 'Okunmamış • Okunma durumu kaydedilemedi.'
                : 'Okundu olarak işaretleniyor…',
            style: TextStyle(color: state.data == false ? AppColors.error : AppColors.teal),
          ),
        ),
        const Divider(height: 28),
        if (task == null)
          const Text('Bağlı görev bulunamadı veya bu göreve erişim yetkiniz yok.')
        else ...[
          Text(item.taskNumber == null ? 'Görev' : 'Görev • ${item.taskNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
          if (item.taskTitle case final title?) Text(title),
          if (item.customerName case final name?) Text(name),
          if (item.elevatorCode case final code?) Text('Asansör • $code'),
        ],
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Kapat')),
        if (task != null)
          FilledButton(
            onPressed: () => Navigator.pop(context, task),
            child: Text(switch (item.type) {
              'BAKIM_HATIRLATMA' => 'Bakım Görevini Aç',
              'ARIZA' => 'Arıza Görevini Aç',
              _ => 'Görev Detayı',
            }),
          ),
      ],
    );
  }
}
