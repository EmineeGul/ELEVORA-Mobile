import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/customer_detail.dart';
import '../../models/elevator_identity.dart';
import '../../widgets/dashboard_task_cards.dart';

class ElevatorIdentityScreen extends StatelessWidget {
  const ElevatorIdentityScreen({
    super.key,
    required this.device,
    required this.onClose,
    required this.onCustomer,
    required this.onTask,
  });

  final ElevatorIdentity device;
  final VoidCallback onClose, onCustomer;
  final ValueChanged<int> onTask;

  String value(String? text) =>
      text == null || text.trim().isEmpty ? 'Kayıt yok' : text.trim();

  String date(DateTime? d) => d == null
      ? 'Kayıt yok'
      : '${d.day} ${turkishMonths[d.month - 1]} ${d.year}';

  Widget field(String name, String? text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(flex: 2, child: Text(name, style: const TextStyle(color: AppColors.muted))),
      Expanded(flex: 3, child: Text(value(text), textAlign: TextAlign.end,
          style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600))),
    ]),
  );

  Widget section(IconData icon, String title, List<Widget> rows,
      {Color color = AppColors.teal}) => Card(
    color: AppColors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 17,
              fontWeight: FontWeight.bold, color: AppColors.navy))),
        ]),
        const Divider(height: 24),
        ...rows,
      ]),
    ),
  );

  Widget task(ElevatorTask t) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text('${taskTypes[t.type] ?? t.type} · ${t.number}'),
    subtitle: Text([taskStatusLabels[t.status] ?? t.status,
      if (t.scheduled != null) date(t.scheduled)].join(' · ')),
    trailing: const Icon(Icons.chevron_right, color: AppColors.teal),
    onTap: () => onTask(t.id),
  );

  @override
  Widget build(BuildContext context) {
    final faults = device.faults;
    final next = device.next;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: BackButton(onPressed: onClose),
          title: const Text('Asansör dijital kimliği')),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(color: AppColors.navy,
              borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            const Icon(Icons.elevator_outlined, size: 42, color: Colors.white),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ASANSÖR KODU', style: TextStyle(color: Colors.white70,
                  fontSize: 12, letterSpacing: 1.4)),
              Text(value(device.code), style: const TextStyle(color: Colors.white,
                  fontSize: 24, fontWeight: FontWeight.bold)),
            ])),
          ]),
        ),
        section(Icons.settings_outlined, 'Teknik bilgiler', [
          field('Marka', device.brand),
          field('Model', device.model),
          field('Seri numarası', device.serial),
          field('Kapasite', device.capacity),
        ]),
        section(Icons.location_on_outlined, 'Müşteri ve konum', [
          field('Müşteri', device.customer),
          field('Bina / blok', null),
          field('Asansör adresi', device.address),
          field('Müşteri adresi', device.customerAddress),
          TextButton(onPressed: onCustomer, child: const Text('Müşteri detayına git')),
        ]),
        const Padding(padding: EdgeInsets.only(bottom: 10),
            child: Text('Aşağıdaki kayıtlar size atanan görevlerle sınırlıdır.',
                style: TextStyle(color: AppColors.muted))),
        section(Icons.event_available_outlined,
            next == null ? 'Planlı bakım görünmüyor' : 'Bakım planlandı', [
          field('Son bakım', date(device.last)),
          field('Sonraki bakım', date(next)),
        ], color: next == null ? AppColors.muted : AppColors.teal),
        section(Icons.warning_amber_rounded, 'Açık arızalar · ${faults.length}', [
          if (faults.isEmpty) const Text('Açık arıza kaydı yok.'),
          ...faults.map(task),
        ], color: faults.isEmpty ? AppColors.teal : AppColors.error),
        section(Icons.assignment_outlined, 'Aktif görevlerim', [
          if (device.tasks.isEmpty) const Text('Aktif görev yok.'),
          ...device.tasks.map(task),
        ]),
        section(Icons.history, 'Bakım geçmişi', [
          if (device.history.isEmpty) const Text('Tamamlanmış bakım kaydı yok.'),
          for (final item in device.history) field(item.number, date(item.date)),
        ]),
      ])),
    );
  }
}
