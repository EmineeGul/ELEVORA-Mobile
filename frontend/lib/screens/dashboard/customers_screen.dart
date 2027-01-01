import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/errors/auth_failure.dart';
import '../../models/customer_summary.dart';
import '../../providers/customer_provider.dart';
import '../../widgets/dashboard_cards.dart';
import '../../widgets/dashboard_task_cards.dart';
import '../../widgets/task_presentation.dart';

class CustomersScreen extends StatelessWidget {
  const CustomersScreen({
    super.key,
    required this.provider,
    required this.onTasks,
    required this.onDetails,
    this.onScan,
    required this.onTask,
  });

  final CustomerProvider provider;
  final VoidCallback? onScan;
  final ValueChanged<int> onTasks;
  final ValueChanged<CustomerSummary> onDetails;
  final ValueChanged<int> onTask;
  static const _contact = MethodChannel('elevora/customer-contact');

  static const _tabs = [
    'Tümü',
    'Aktif Görevi Olanlar',
    'Bakım Yaklaşanlar',
    'Arızası Olanlar',
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: provider,
    builder: (context, _) => _content(context),
  );

  Widget _content(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Row(
        children: [
          Expanded(
            child: Text(
              'Müşteriler',
              style: TextStyle(
                color: AppColors.navy,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DashboardIcon(Icons.groups_outlined, AppColors.teal),
        ],
      ),
      if (onScan != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: DashboardQuickAction('QR Tara', Icons.qr_code_scanner, onScan!),
        ),
      const SizedBox(height: 6),
      const Text(
        'Görevlerinizle ilişkili müşterileri, binaları ve asansörleri görüntüleyin.',
      ),
      const SizedBox(height: 16),
      _pair(
        _stat('Müşteriler', provider.customerCount, Icons.groups_outlined, AppColors.navy),
        _stat('Asansörler', provider.elevatorCount, Icons.elevator_outlined, AppColors.teal),
      ),
      const SizedBox(height: 10),
      _pair(
        _stat('Aktif Görevler', provider.activeTaskCount, Icons.assignment_outlined, AppColors.info),
        _stat('Açık Arızalar', provider.openFaultCount, Icons.warning_amber_outlined, AppColors.error),
      ),
      const SizedBox(height: 16),
      TextFormField(
        initialValue: provider.query,
        onChanged: provider.search,
        decoration: InputDecoration(
          hintText: 'Müşteri adı, kodu veya ID ara…',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            tooltip: 'Filtrele ve sırala',
            onPressed: () => _filters(context),
            icon: const Icon(Icons.tune),
          ),
        ),
      ),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final tab in CustomerFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: provider.filter == tab,
                  onSelected: (_) => provider.apply(tab, provider.sort),
                  showCheckmark: false,
                  selectedColor: AppColors.navy,
                  backgroundColor: AppColors.white,
                  shape: const StadiumBorder(),
                  label: Text(_tabs[tab.index]),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: provider.filter == tab ? AppColors.white : AppColors.muted,
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      ..._alerts(),
      Text('Müşteri Listesi', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      if (provider.customers.isEmpty)
        _listState()
      else if (provider.visible.isEmpty)
        const DashboardCard(child: Text('Arama ve filtrelere uygun müşteri bulunamadı.'))
      else
        for (final customer in provider.visible)
          Padding(
            key: ValueKey(customer.customerId),
            padding: const EdgeInsets.only(bottom: 12),
            child: _customerCard(context, customer),
          ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.teal.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: AppColors.teal, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Müşteri Bilgileri Hakkında',
                    style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Yalnızca görevlerinizle ilişkili ve erişim yetkiniz bulunan '
                    'müşteri, bina ve asansör bilgilerini görüntüleyebilirsiniz.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );

  void _filters(BuildContext context) {
    var filter = provider.filter;
    var order = provider.sort;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, update) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Filtrele ve Sırala', style: _emphasis),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final option in CustomerFilter.values)
                  ChoiceChip(
                    label: Text(_tabs[option.index]),
                    selected: filter == option,
                    onSelected: (_) => update(() => filter = option),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButton<CustomerSort>(
              value: order,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: CustomerSort.name, child: Text('Müşteri adı (A–Z)')),
                DropdownMenuItem(value: CustomerSort.maintenance, child: Text('En yakın bakım tarihi')),
                DropdownMenuItem(value: CustomerSort.active, child: Text('En çok aktif görev')),
              ],
              onChanged: (value) {
                if (value != null) update(() => order = value);
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                provider.apply(filter, order);
                Navigator.pop(sheet);
              },
              child: const Text('Filtreleri Uygula'),
            ),
            TextButton(
              onPressed: () {
                provider.apply(CustomerFilter.all, CustomerSort.name);
                Navigator.pop(sheet);
              },
              child: const Text('Filtreleri Temizle'),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _alerts() {
    if (provider.alertsLoading) return [const LinearProgressIndicator()];
    if (provider.alertsFailure != null) {
      return [
        TextButton.icon(
          onPressed: provider.loadAlerts,
          icon: const Icon(Icons.refresh),
          label: const Text('Acil uyarılar alınamadı. Tekrar dene'),
        ),
      ];
    }
    final names = {for (final c in provider.customers) c.customerId: c.displayName};
    return [
      for (final task in provider.urgentFaults)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DashboardCard(
            urgent: true,
            onTap: () => onTask(task.id),
            child: Row(
              children: [
                const DashboardIcon(Icons.warning_amber_outlined, AppColors.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Acil Müdahale Bekleyen Müşteri',
                          style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                      Text(names[task.customerId]!),
                      Text('${task.number} • ${taskPriorities[task.priority]} öncelik'),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, semanticLabel: 'Görev detayı'),
              ],
            ),
          ),
        ),
    ];
  }

  Widget _listState() {
    if (provider.loading) {
      return const LinearProgressIndicator(
        color: AppColors.teal,
        semanticsLabel: 'Müşteriler yükleniyor',
      );
    }
    final failure = provider.failure;
    if (failure != null) {
      return DashboardCard(
        outlined: true,
        child: Column(
          children: [
            Text(
              switch (failure) {
                AuthFailure.connection || AuthFailure.timeout || AuthFailure.forbidden =>
                  failure.message,
                _ => 'Müşteri listesi alınamadı.',
              },
              textAlign: TextAlign.center,
            ),
            TextButton.icon(
              onPressed: provider.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar dene'),
            ),
          ],
        ),
      );
    }
    return const DashboardCard(
      outlined: true,
      child: Text(
        'Görevlerinizle ilişkili müşteri bulunamadı.',
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _customerCard(BuildContext context, CustomerSummary customer) {
    final phone = customer.phone?.trim() ?? '';
    final address = customer.address?.trim() ?? '';
    final subtitle = [customer.code, customer.type]
        .whereType<String>()
        .where((value) => value.trim().isNotEmpty)
        .join(' • ');
    final counts = {
      'Bina': customer.buildingCount,
      'Asansör': customer.elevatorCount,
      'Aktif Görev': customer.activeTaskCount,
      'Açık Arıza': customer.openFaultCount,
    }..removeWhere((_, value) => value == null);
    final tags = [
      if ((customer.activeTaskCount ?? 0) > 0)
        const DashboardTag('Aktif Görev', AppColors.info),
      if (customer.nextMaintenanceAt != null)
        const DashboardTag('Yaklaşan Bakım', AppColors.teal),
      if ((customer.openFaultCount ?? 0) > 0)
        const DashboardTag('Açık Arıza', AppColors.error),
    ];
    final details = {
      Icons.location_on_outlined: customer.address,
      Icons.person_outline: customer.contactPerson,
      Icons.phone_outlined: customer.phone,
      Icons.mail_outline: customer.email,
    };
    return DashboardCard(
      outlined: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const DashboardIcon(Icons.business_outlined, AppColors.teal),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customer.displayName, style: _emphasis),
                    if (subtitle.isNotEmpty) Text(subtitle),
                  ],
                ),
              ),
            ],
          ),
          if (tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Wrap(spacing: 6, runSpacing: 6, children: tags),
            ),
          if (counts.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final entry in counts.entries)
                    Expanded(
                      child: Column(
                        children: [
                          Text('${entry.value}', style: _emphasis),
                          Text(entry.key, textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          if (customer.nextMaintenanceAt case final date?)
            _detail(Icons.event_outlined, 'Yaklaşan bakım • ${formatTaskDate(date)}'),
          if (customer.lastCompletedAt case final date?)
            _detail(Icons.task_alt, 'Son işlem • ${formatTaskDate(date)}'),
          for (final entry in details.entries)
            if (entry.value case final value? when value.trim().isNotEmpty)
              _detail(entry.key, value),
          const Divider(color: AppColors.border),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: phone.isEmpty ? null : () => _open(context, 'dial', phone),
                icon: const Icon(Icons.phone_outlined, size: 18),
                label: const Text('Ara'),
              ),
              TextButton.icon(
                onPressed: address.isEmpty ? null : () => _open(context, 'map', address),
                icon: const Icon(Icons.directions_outlined, size: 18),
                label: const Text('Yol Tarifi'),
              ),
              TextButton.icon(
                onPressed: () => onTasks(customer.customerId),
                icon: const Icon(Icons.assignment_outlined, size: 18),
                label: const Text('Görevleri Gör'),
                style: TextButton.styleFrom(foregroundColor: AppColors.teal),
              ),
              TextButton.icon(
                onPressed: () => onDetails(customer),
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Detaylar'),
                style: TextButton.styleFrom(foregroundColor: AppColors.teal),
              ),
            ],
          ),
          if (phone.isEmpty || address.isEmpty)
            Text(
              phone.isEmpty && address.isEmpty
                  ? 'Telefon ve adres bilgisi bulunmuyor.'
                  : phone.isEmpty ? 'Telefon bilgisi bulunmuyor.' : 'Adres bilgisi bulunmuyor.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, String action, String value) async {
    try {
      if (await _contact.invokeMethod<bool>(action, value) == true) return;
    } on PlatformException {
      // The device could not open the requested application.
    } on MissingPluginException {
      // This platform has no registered contact handler.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uygun uygulama açılamadı.')),
      );
    }
  }

  static const _emphasis = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.navy,
  );

  Widget _detail(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Icon(icon, size: 17, color: AppColors.teal),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );

  Widget _pair(Widget left, Widget right) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ],
    ),
  );

  Widget _stat(String label, int? count, IconData icon, Color color) => DashboardCard(
    outlined: true,
    child: Row(
      children: [
        DashboardIcon(icon, color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                count?.toString() ?? '—',
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      ],
    ),
  );
}
