import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/errors/auth_failure.dart';
import '../../models/customer_detail.dart';
import '../../models/approval_history.dart';
import '../../widgets/attachment_preview.dart';
import '../../widgets/report_sections.dart';
import '../../providers/customer_detail_provider.dart';
import '../../widgets/dashboard_cards.dart';
import '../../widgets/dashboard_task_cards.dart';
import '../../widgets/task_presentation.dart';

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key, required this.provider, required this.onTask});

  final CustomerDetailProvider provider;
  final ValueChanged<int> onTask;
  static const _contact = MethodChannel('elevora/customer-contact');

  static const _title = TextStyle(
    color: AppColors.navy,
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );
  static const _empty = Text('Henüz veri bulunmuyor.');

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: provider,
    builder: (context, _) {
      final detail = provider.detail;
      return RefreshIndicator(
        onRefresh: provider.load,
        color: AppColors.teal,
        child: detail == null ? _state() : _content(context, detail),
      );
    },
  );

  Widget _state() {
    final failure = provider.failure;
    final message = switch (failure) {
      AuthFailure.forbidden => 'Bu müşteri için erişim yetkiniz yok.',
      AuthFailure.invalidCredentials => 'Oturumunuz sona erdi.',
      AuthFailure.notFound => 'Müşteri bulunamadı veya erişiminiz yok.',
      AuthFailure.timeout || AuthFailure.connection => failure!.message,
      null => 'Müşteri detay bilgisi bulunmuyor.',
      _ => 'Müşteri bilgileri alınamadı.',
    };
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        if (provider.loading)
          const LinearProgressIndicator(
            color: AppColors.teal,
            semanticsLabel: 'Müşteri bilgileri yükleniyor',
          )
        else
          DashboardCard(
            outlined: true,
            child: Column(
              children: [
                Text(message, textAlign: TextAlign.center),
                if (failure != null && failure != AuthFailure.forbidden &&
                    failure != AuthFailure.invalidCredentials)
                  TextButton.icon(
                    onPressed: provider.load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tekrar dene'),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _content(BuildContext context, CustomerDetail detail) {
    final customer = detail.customer;
    final contact = <String, String?>{
      'Yetkili kişi': customer.contactPerson,
      'Telefon': customer.phone,
      'E-posta': customer.email,
    }..removeWhere((_, value) => value == null || value.trim().isEmpty);
    final address = customer.address?.trim();
    final elevator = provider.selectedElevator;
    final next = elevator?.nextMaintenanceAt;
    final maintenance = elevator?.lastMaintenanceAt;
    final active = elevator?.activeTaskCount;
    return ListView(
      key: ValueKey(customer.customerId),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        DashboardCard(
          outlined: true,
          child: Row(
            children: [
              const DashboardIcon(Icons.business_outlined, AppColors.teal),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customer.displayName, style: _title),
                    if (customer.name?.isNotEmpty == true)
                      Text('Müşteri #${customer.customerId}'),
                    if (customer.code case final code? when code.trim().isNotEmpty)
                      Text('Kod: $code'),
                    if (customer.type case final type? when type.trim().isNotEmpty)
                      Text(type),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _pair(
          _stat('Binalar', customer.buildingCount, Icons.apartment, AppColors.navy),
          _stat('Asansörler', customer.elevatorCount, Icons.elevator_outlined, AppColors.teal),
        ),
        const SizedBox(height: 10),
        _pair(
          _stat('Aktif Görevler', customer.activeTaskCount, Icons.assignment_outlined, AppColors.info),
          _stat('Açık Arızalar', customer.openFaultCount, Icons.warning_amber_outlined, AppColors.error),
        ),
        const SizedBox(height: 16),
        _section(
          'Müşteri ve İletişim Bilgileri',
          Icons.contacts_outlined,
          expanded: true,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final entry in contact.entries)
                Text('${entry.key}: ${entry.value}'),
              _contactAction(context, customer.phone, dial: true),
            ],
          ),
        ),
        _section(
          'Hizmet Adresi',
          Icons.location_on_outlined,
          expanded: true,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (address != null && address.isNotEmpty) Text(address),
              _contactAction(context, address, dial: false),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text('Binalar ve Asansörler', style: _title),
        const SizedBox(height: 10),
        DashboardCard(
          outlined: true,
          child: Column(
            children: [
              _selector('Bina', Icons.apartment, provider.buildingIds,
                  provider.buildingId, provider.selectBuilding, allowAll: true),
              const SizedBox(height: 12),
              _selector('Asansör', Icons.elevator_outlined, provider.elevatorIds,
                  elevator?.elevatorId, provider.selectElevator),
              if (elevator != null) ...[
                const Divider(height: 24, color: AppColors.border),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Asansör #${elevator.elevatorId}', style: _title),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 16,
                        children: [
                          Text('Aktif görev: ${active ?? '—'}'),
                          Text('Açık arıza: ${elevator.openFaultCount ?? '—'}'),
                        ],
                      ),
                      Text('Son bakım: ${maintenance == null ? '—' : formatTaskDate(maintenance)}'),
                      Text('Yaklaşan bakım: ${next == null ? '—' : formatTaskDate(next)}'),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        _section(
          'Teknik Özellikler',
          Icons.settings_outlined,
          expanded: true,
          content: _facts({
            'Asansör kimliği': elevator == null ? null : '#${elevator.elevatorId}',
            'Asansör türü': null,
            'Marka': null,
            'Model': null,
            'Seri numarası': null,
            'Kapasite': null,
            'Durak sayısı': null,
            'Hız': null,
            'Kurulum yılı': null,
          }),
        ),
        _section(
          'Kontrol ve Kullanım Bilgileri',
          Icons.fact_check_outlined,
          content: _facts(const {
            'Son periyodik kontrol': null,
            'Periyodik kontrol sonucu': null,
            'Teknik değerlendirme': null,
            'Kullanım bilgileri': null,
          }),
        ),
        _section(
          'Bakım Bilgileri',
          Icons.build_outlined,
          content: _facts({
            'Son tamamlanan bakım': maintenance == null ? null : formatTaskDate(maintenance),
            'Yaklaşan bakım': next == null ? null : formatTaskDate(next),
          }),
        ),
        _section(
          'Aktif Görevler',
          Icons.assignment_outlined,
          content: _tasks(elevator, upcoming: false),
        ),
        _section(
          'Yaklaşan Bakım Planları',
          Icons.event_outlined,
          content: _tasks(elevator, upcoming: true),
        ),
        ..._archiveSections(context, elevator),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.teal.withValues(alpha: .09),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: AppColors.teal),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Teknik Bilgiler Hakkında', style: _title),
                    SizedBox(height: 6),
                    Text('Bu ekranda yalnızca görevleriniz kapsamında erişebildiğiniz '
                        'müşteri bilgilerini görüntüleyebilirsiniz. Kayıtlar salt okunurdur.'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _date(DateTime? value) =>
      value == null ? 'Tarih bilgisi bulunmuyor' : formatTaskDate(value);

  List<Widget> _archiveSections(BuildContext context, CustomerElevator? elevator) {
    final archive = elevator?.archive;
    Widget entries(String empty, List<Widget> children) {
      if (provider.loading) return const LinearProgressIndicator(color: AppColors.teal);
      if (elevator == null) return const Text('Asansör bilgisi bulunmuyor.');
      if (archive == null) {
        return TextButton.icon(
          onPressed: provider.load,
          icon: const Icon(Icons.refresh),
          label: const Text('Kayıtlar alınamadı. Tekrar dene'),
        );
      }
      return children.isEmpty ? Text(empty) : Column(children: children);
    }

    return [
      _section('Teknik İşlem Geçmişi', Icons.history,
        content: entries('Tamamlanan işlem bulunmuyor.', [
          if (archive != null)
            for (final op in archive.operations)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${historyTypes[op.type] ?? op.type} • ${op.number}'),
                subtitle: Text('${_date(op.completedAt)}\nTeknik sonuç: ${op.assessment ?? 'Bilgi bulunmuyor'}'),
                trailing: const Icon(Icons.chevron_right, semanticLabel: 'Görev detayı'),
                onTap: () => onTask(op.taskId),
              ),
        ]),
      ),
      _section('Değiştirilen Parçalar', Icons.handyman_outlined,
        content: entries('Parça değişimi kaydı bulunmuyor.', [
          if (archive != null)
            for (final part in archive.parts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${part.name} • ${part.quantity} ${part.unit}'),
                subtitle: Text([
                  part.number,
                  'Kayıt tarihi: ${_date(part.recordedAt)}',
                  if (part.oldSerial?.trim().isNotEmpty == true) 'Sökülen seri: ${part.oldSerial}',
                  if (part.serials.isNotEmpty) 'Takılan seri: ${part.serials.join(', ')}',
                ].join('\n')),
                trailing: const Icon(Icons.chevron_right, semanticLabel: 'Görev detayı'),
                onTap: () => onTask(part.taskId),
              ),
        ]),
      ),
      _section('Raporlar ve Teknik Belgeler', Icons.description_outlined,
        content: entries('Servis raporu veya teknik belge bulunmuyor.', [
          if (provider.reports?.working == true)
            const LinearProgressIndicator(color: AppColors.teal),
          if (archive != null) ...[
            for (final report in archive.reports) _reportTile(context, report),
            for (final file in archive.files)
              if (file.mime == 'application/pdf') _fileTile(context, file),
          ],
        ]),
      ),
      _section('Saha Fotoğrafları', Icons.photo_library_outlined,
        content: entries('Saha fotoğrafı bulunmuyor.', [
          if (archive != null)
            for (final file in archive.files)
              if (file.mime.startsWith('image/')) _fileTile(context, file),
        ]),
      ),
    ];
  }

  Widget _reportTile(BuildContext context, ArchiveReport report) {
    final busy = provider.reports?.working ?? true;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('Servis raporu • ${report.number}'),
      subtitle: Text('${_date(report.savedAt)}\n${decisionLabel(report.decision)}'),
      onTap: busy ? null : () => _openReport(context, report, download: false),
      trailing: IconButton(
        tooltip: 'PDF indir',
        icon: const Icon(Icons.download_outlined, color: AppColors.teal),
        onPressed: busy ? null : () => _openReport(context, report, download: true),
      ),
    );
  }

  Future<void> _openReport(BuildContext context, ArchiveReport report, {required bool download}) async {
    final reports = provider.reports;
    final selected = provider.selectedElevator;
    if (reports == null || selected?.archive?.reports.contains(report) != true) return;
    if (download) {
      await reports.download(report.taskId, report.submission, report.decision);
    } else {
      final data = await reports.report(report.taskId, report.submission);
      if (!context.mounted || provider.selectedElevator != selected) return;
      if (data != null) {
        await Navigator.of(context).push<void>(MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text('Servis Raporu • ${report.number}')),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(decisionLabel(data.detail.item.approval), style: _title),
                  Text('${data.detail.item.task.number} • ${_date(report.savedAt)}'),
                  Text(data.draft['description'] ?? ''),
                  Text(data.draft['recommendations'] ?? ''),
                  ReportSections(data, preview: true),
                ],
              ),
            ),
          ),
        ));
        return;
      }
    }
    final message = reports.message;
    if (context.mounted && provider.selectedElevator == selected && message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Widget _fileTile(BuildContext context, ArchiveFile file) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(file.mime == 'application/pdf' ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
        color: AppColors.teal),
    title: Text(file.name),
    subtitle: Text(_date(file.created)),
    trailing: const Icon(Icons.visibility_outlined, semanticLabel: 'Önizle'),
    onTap: () {
      final repository = provider.attachments(file);
      if (repository == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dosya önizlemesi kullanılamıyor.')),
        );
        return;
      }
      Navigator.of(context).push<void>(MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(file.name)),
          body: SafeArea(child: FileImageView(repository, file.id, full: true)),
        ),
      ));
    },
  );

  Widget _facts(Map<String, String?> facts) => Column(
    children: [
      for (final entry in facts.entries)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(entry.key)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.value ?? 'Bilgi bulunmuyor',
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: AppColors.navy),
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _tasks(CustomerElevator? elevator, {required bool upcoming}) {
    if (provider.loading) return const LinearProgressIndicator(color: AppColors.teal);
    if (elevator == null) return const Text('Asansör bilgisi bulunmuyor.');
    final tasks = elevator.activeTasks;
    if (tasks == null) {
      return TextButton.icon(
        onPressed: provider.load,
        icon: const Icon(Icons.refresh),
        label: const Text('Görevler alınamadı. Tekrar dene'),
      );
    }
    final items = upcoming ? tasks.where((task) => task.upcomingMaintenance) : tasks;
    if (items.isEmpty) {
      return Text(upcoming ? 'Yaklaşan bakım planı yok.' : 'Aktif görev yok.');
    }
    return Column(
      children: [
        for (final task in items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () => onTask(task.id),
            leading: DashboardIcon(taskTypeIcon(task.type), AppColors.teal),
            title: Text('${task.number} • ${taskTypes[task.type] ?? task.type}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.scheduled == null
                    ? 'Planlanan tarih: Bilgi bulunmuyor'
                    : formatTaskDate(task.scheduled!)),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    DashboardTag(taskStatusLabels[task.status] ?? task.status,
                        taskStatusColor(task.status)),
                    if (task.priority case final priority?)
                      DashboardTag(taskPriorities[priority] ?? priority,
                          taskPriorityColor(priority))
                    else
                      const Text('Öncelik: Bilgi bulunmuyor'),
                  ],
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right, semanticLabel: 'Görev detayı'),
          ),
      ],
    );
  }

  Widget _pair(Widget left, Widget right) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Expanded(child: left), const SizedBox(width: 10), Expanded(child: right)],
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
              Text(count?.toString() ?? '—', style: _title.copyWith(fontSize: 21)),
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _contactAction(BuildContext context, String? raw, {required bool dial}) {
    final value = raw?.trim() ?? '';
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: value.isEmpty ? null : () async {
            var opened = false;
            try {
              opened = await _contact.invokeMethod<bool>(dial ? 'dial' : 'map', value) ?? false;
            } on PlatformException {
              opened = false;
            } on MissingPluginException {
              opened = false;
            }
            if (!opened && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Uygun uygulama açılamadı.')),
              );
            }
          },
          icon: Icon(dial ? Icons.phone_outlined : Icons.directions_outlined),
          label: Text(dial ? 'Ara' : 'Yol Tarifi'),
        ),
        if (value.isEmpty)
          Text(dial ? 'Telefon bilgisi bulunmuyor.' : 'Adres bilgisi bulunmuyor.'),
      ],
    );
  }

  Widget _selector(
    String label,
    IconData icon,
    Iterable<int> ids,
    int? selected,
    ValueChanged<int?> onChanged, {
    bool allowAll = false,
  }) => InputDecorator(
    decoration: InputDecoration(
      labelText: label,
      enabled: ids.isNotEmpty,
      prefixIcon: Icon(icon),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        isExpanded: true,
        isDense: true,
        value: selected,
        disabledHint: Text(allowAll ? 'Bina ilişkisi bulunmuyor.' : 'Asansör bilgisi bulunmuyor.'),
        hint: allowAll ? const Text('Tüm binalar') : null,
        items: [
          if (allowAll && ids.isNotEmpty)
            const DropdownMenuItem<int>(value: null, child: Text('Tüm binalar')),
          for (final id in ids)
            DropdownMenuItem(value: id, child: Text('$label #$id')),
        ],
        onChanged: ids.isEmpty ? null : onChanged,
      ),
    ),
  );

  Widget _section(String title, IconData icon, {bool expanded = false, Widget content = _empty}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            key: PageStorageKey((provider.customerId, title)),
            initiallyExpanded: expanded,
            shape: const Border(),
            leading: Icon(icon, color: AppColors.teal, size: 20),
            title: Text(title, style: _title.copyWith(fontSize: 14)),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            children: [Align(alignment: Alignment.centerLeft, child: content)],
          ),
        ),
      );
}
