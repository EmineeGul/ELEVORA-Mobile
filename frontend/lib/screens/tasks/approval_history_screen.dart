import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/approval_history.dart';
import '../../models/service_report.dart';
import '../../models/task_list.dart';
import '../../providers/approval_history_provider.dart';
import '../../repositories/approval_repository.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/report_sections.dart';
import '../../widgets/task_presentation.dart';
import '../../widgets/task_search.dart';

class HistoryLink extends StatelessWidget {
  const HistoryLink(this.open, {super.key});
  final VoidCallback open;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    child: ListTile(
      leading: const Icon(Icons.fact_check_outlined, color: AppColors.teal),
      title: const Text(
        'Onay ve İşlem Geçmişi',
        style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: open,
    ),
  );
}

class ApprovalHistoryScreen extends StatefulWidget {
  const ApprovalHistoryScreen(this.repository, {super.key, this.readOnly = false});
  final bool readOnly;
  final ApprovalRepository repository;
  @override
  State<ApprovalHistoryScreen> createState() => _HistoryState();
}

class _HistoryState extends State<ApprovalHistoryScreen> {
  late final p = ApprovalHistoryProvider(widget.repository);
  final search = TextEditingController();
  final scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    p.addListener(_session);
    p.load();
  }

  void _session() {
    if (p.expired && mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context, 'sessionExpired');
    }
  }

  @override
  void dispose() {
    p.dispose();
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void clear() {
    search.clear();
    p.clear();
  }

  void select(String key) {
    p.select(key);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> filters() async {
    final values = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _Filters(p),
    );
    if (values == null || !mounted) return;
    if (values.isEmpty) {
      clear();
    } else {
      p.apply(values);
    }
  }

  Future<void> preview(int task, int submission) async {
    final r = await p.report(task, submission);
    if (r == null || !mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Geçmiş Servis Raporu')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${r.draft['number']} • Sürüm ${r.draft['version']}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    '${r.detail.item.task.number} • ${r.detail.item.task.title}',
                  ),
                  Text(decisionLabel(r.detail.item.approval)),
                  Text(
                    signatureLabels[r.content['deliveryStatus']] ??
                        'Teslim kaydı bulunmuyor',
                  ),
                  Text(
                    'Teknisyen beyanı • ${reportDate(r.draft['declaredAt'])}',
                  ),
                  Text(r.draft['description'] ?? ''),
                  Text(r.draft['recommendations'] ?? ''),
                  ReportSections(r, preview: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (mounted) await p.load();
  }

  Future<void> revise(ReportMap item) async {
    final started = item['status'] == 'devam_ediyor';
    if (!started) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          title: const Text('Revizyonu Başlat'),
          content: Text(
            '${item['note'] ?? ''}\n\nÇalışma süresi devam edecek. Düzeltmeye başlamak istiyor musunuz?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Revizyonu Başlat'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    final detail = await p.revise(item['id'], started);
    if (mounted && detail != null) Navigator.pop(context, detail);
  }

  Widget stat(String key, IconData icon, Color color) {
    final selected = p.status == key;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.all(4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? color : AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => select(key),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.data == null ? '—' : '${p.data!.counts[key] ?? 0}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: AppColors.navy,
                      ),
                    ),
                    Text(
                      key == 'all' ? 'Toplam Kayıt' : historyLabels[key]!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget banner(
    String title,
    String body,
    Color color,
    IconData icon, {
    Widget? action,
  }) => Container(
    padding: const EdgeInsets.all(14),
    margin: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      color: color.withValues(alpha: .09),
      border: Border.all(color: color.withValues(alpha: .42)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(height: 6),
              Text(body),
              ?action,
            ],
          ),
        ),
      ],
    ),
  );

  Widget header() {
    final count = p.data?.counts['correction'] ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Onay ve İşlem Geçmişi',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        const Text(
          'Gönderdiğiniz görevlerin onay durumunu ve geçmiş servis kayıtlarınızı takip edin.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: stat('all', Icons.assignment_outlined, AppColors.navy),
            ),
            Expanded(
              child: stat('pending', Icons.hourglass_top, AppColors.info),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: stat('correction', Icons.edit_note, AppColors.warning),
            ),
            Expanded(
              child: stat('completed', Icons.task_alt, AppColors.success),
            ),
          ],
        ),
        if (count > 0)
          banner(
            '$count Görev İçin Düzeltme İstendi',
            'Yöneticinizin değerlendirmelerini inceleyerek gerekli düzeltmeleri tamamlayınız.',
            AppColors.warning,
            Icons.warning_amber,
            action: TextButton(
              onPressed: () => select('correction'),
              child: const Text('Düzeltmeleri Gör'),
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TaskSearch(
                controller: search,
                hint: 'Görev, müşteri veya rapor ara...',
                limit: 160,
                onChanged: p.searchFor,
                onSubmit: p.load,
                onClear: () {
                  search.clear();
                  p.searchFor('');
                },
              ),
            ),
            IconButton(
              tooltip: 'Görevleri Filtrele',
              onPressed: p.data == null ? null : filters,
              icon: const Icon(Icons.tune),
            ),
          ],
        ),
        if (p.filters.isNotEmpty || p.status == 'cancelled')
          Wrap(
            spacing: 6,
            children: [
              if (p.status == 'cancelled')
                const Chip(label: Text('İptal Edildi')),
              for (final e in p.filters.entries)
                Chip(
                  label: Text(switch (e.key) {
                    'customerId' => 'Müşteri #${e.value}',
                    'elevatorId' => 'Asansör #${e.value}',
                    'dateFrom' => 'Başlangıç ${e.value}',
                    'dateTo' => 'Bitiş ${e.value}',
                    _ =>
                      historyTypes[e.value] ??
                          signatureLabels[e.value] ??
                          e.value,
                  }),
                ),
              TextButton(
                onPressed: clear,
                child: const Text('Filtreleri Temizle'),
              ),
            ],
          ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final key in historyLabels.keys.where(
                (k) => k != 'cancelled',
              ))
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    selected: p.status == key,
                    showCheckmark: false,
                    selectedColor: AppColors.navy,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: p.status == key ? Colors.white : AppColors.navy,
                    ),
                    label: Text(
                      '${historyLabels[key]} (${p.data?.counts[key] ?? '—'})',
                    ),
                    onSelected: (_) => select(key),
                  ),
                ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                p.data == null ? '' : '${p.data!.total} kayıt bulundu',
              ),
            ),
            Flexible(
              child: PopupMenuButton<String>(
                tooltip: 'Sırala',
                onSelected: p.order,
                itemBuilder: (_) => [
                  for (final e in historySorts.entries)
                    PopupMenuItem(value: e.key, child: Text(e.value)),
                ],
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.swap_vert),
                      Flexible(child: Text(historySorts[p.sort]!)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget empty() {
    final filtered = p.search.trim().isNotEmpty || p.filters.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Text(
            filtered
                ? 'Sonuç Bulunamadı'
                : switch (p.status) {
                    'pending' => 'Onay Bekleyen Göreviniz Yok',
                    'correction' => 'Düzeltme Bekleyen Göreviniz Yok',
                    'completed' => 'Tamamlanan Göreviniz Yok',
                    'cancelled' => 'İptal Edilen Göreviniz Yok',
                    _ => 'Henüz İşlem Geçmişiniz Yok',
                  },
          ),
          if (filtered)
            TextButton(
              onPressed: clear,
              child: const Text('Filtreleri Temizle'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: p,
    builder: (context, _) => AppShell(
      tab: AppTab.tasks,
      pages: const [],
      onSelected: (tab) => Navigator.pop(context, tab),
      appBar: ElevoraAppBar(
        title: 'Görev Onayları',
        unread: p.data?.unread ?? 0,
        onBack: () => Navigator.pop(context),
        onNotifications: () => Navigator.pop(context, 'notifications'),
      ),
      detail: Column(
        children: [
          if (p.working || p.busy) const LinearProgressIndicator(),
          if (p.message != null)
            Material(
              color: Colors.white,
              child: ListTile(
                title: Text(p.message!),
                trailing: IconButton(
                  tooltip: 'Kapat',
                  onPressed: () => setState(() => p.message = null),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: p.load,
              child: CustomScrollView(
                controller: scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
                    sliver: SliverToBoxAdapter(child: header()),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    sliver: SliverList.builder(
                      itemCount: p.rows.length,
                      itemBuilder: (context, i) => _HistoryCard(
                        p,
                        p.rows[i],
                        preview,
                        widget.readOnly ? null : revise,
                        key: ValueKey((p.generation, p.rows[i]['id'])),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(14),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [
                          if (p.error != null) ...[
                            Text(p.error!),
                            TextButton(
                              onPressed: () => p.load(more: p.rows.isNotEmpty),
                              child: const Text('Tekrar Dene'),
                            ),
                          ] else if (!p.busy && p.rows.isEmpty)
                            empty()
                          else if (!p.busy && p.data?.more == true)
                            OutlinedButton(
                              onPressed: () => p.load(more: true),
                              child: const Text('Daha Fazla Göster'),
                            ),
                          banner(
                            'Görev Onay Süreci Hakkında',
                            'Teknik işlemler ve müşteri teslim kayıtları tamamlandıktan sonra görev yönetici değerlendirmesine sunulur. Görev, yetkili yönetici tarafından onaylandığında tamamlanmış olarak kaydedilir.\n\nDüzeltme istenen görevlerde yönetici açıklamalarını inceleyerek gerekli güncellemeleri yapabilirsiniz.',
                            AppColors.teal,
                            Icons.info_outline,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard(this.p, this.item, this.preview, this.revise, {super.key});
  final ApprovalHistoryProvider p;
  final ReportMap item;
  final void Function(int, int) preview;
  final ValueChanged<ReportMap>? revise;
  int get id => item['id'];

  Widget links(ReportMap data) {
    final submission = data['submission'] ?? data['id'];
    if (data['report'] == null || submission == null) {
      return const Text('Bu gönderimde geçmiş rapor kopyası bulunmuyor.');
    }
    return Wrap(
      spacing: 8,
      children: [
        TextButton(
          onPressed: p.working ? null : () => preview(id, submission),
          child: const Text('Raporu Gör'),
        ),
        TextButton.icon(
          onPressed: p.working
              ? null
              : () => p.download(id, submission, data['decision']),
          icon: const Icon(Icons.download_outlined),
          label: const Text('PDF İndir'),
        ),
      ],
    );
  }

  Widget review(ReportMap row) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gönderim ${row['sequence']} • ${reportDate(row['submitted'])}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(decisionLabel(row['decision'])),
        if (row['reviewed'] != null)
          Text(
            '${row['reviewer'] ?? 'Yetkili belirtilmedi'} • ${reportDate(row['reviewed'])}',
          ),
        if (row['note'] != null) Text(row['note']),
        if (row['revision'] != null)
          Text('Revizyon başlangıcı • ${reportDate(row['revision'])}'),
        if (row['report'] != null)
          Text('${row['report']} • Sürüm ${row['version']}'),
        Text(
          'Gönderim anı • ${signatureLabels[row['signature']] ?? 'Teslim kaydı yok'}',
        ),
        if (row['recipient'] != null)
          Text('${row['recipient']} • ${row['authority'] ?? ''}'),
        if (row['delivered'] != null)
          Text('Teslim • ${reportDate(row['delivered'])}'),
        if (row['reason'] != null)
          Text('${row['reason']} • ${row['explanation'] ?? ''}'),
        links(row),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final key = item['category'];
    final approved = const {
      'CRM_ONAY',
      'YEREL_ONAY',
    }.contains(item['decision']);
    final started = key == 'correction' && item['status'] == 'devam_ediyor';
    final (label, color, icon) = switch (key) {
      'pending' => ('Onay Bekliyor', AppColors.info, Icons.hourglass_top),
      'correction' => (
        started ? 'Revizyon Devam Ediyor' : 'Düzeltme İstendi',
        AppColors.warning,
        Icons.edit_note,
      ),
      'completed' => ('Tamamlandı', AppColors.success, Icons.task_alt),
      _ => ('İptal Edildi', AppColors.muted, Icons.block),
    };
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: key == 'correction' ? color : AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  taskTypeIcon(item['type']),
                  color: taskPriorityColor(item['priority']),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    historyTypes[item['type']] ?? item['title'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                if (item['fresh'] == true) const Badge(label: Text('Yeni')),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  item['number'],
                  style: const TextStyle(color: AppColors.muted),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 16, color: color),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          label,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(item['title']),
            Text('Son işlem • ${reportDate(item['activity'])}'),
            Text(
              'Müşteri ${item['customerId'] ?? '—'} • Asansör ${item['elevatorId'] ?? '—'}',
            ),
            Text('${item['technician']} • ${reportDate(item['scheduled'])}'),
            if (item['submitted'] != null)
              Text('Son gönderim • ${reportDate(item['submitted'])}'),
            if (item['milliseconds'] != null)
              Text(
                'Çalışma • ${Duration(milliseconds: item['milliseconds']).toString().split('.').first}',
              ),
            if (key != 'cancelled') ...[
              ReportProgress({
                'İşlem': item['submission'] != null,
                'Rapor': item['report'] != null,
                'İmza': item['signature'] == 'SIGNED',
                'Onay': approved,
              }),
              Text(signatureLabels[item['signature']] ?? 'Teslim kaydı yok'),
              if (key == 'pending')
                const Text(
                  'Görev yönetici değerlendirmesini bekliyor.',
                  style: TextStyle(color: AppColors.info),
                ),
              if (key == 'completed' && approved) ...[
                const Text(
                  'Görev yetkili yönetici tarafından onaylandı.',
                  style: TextStyle(color: AppColors.success),
                ),
                Text(
                  '${item['reviewer'] ?? 'Yetkili belirtilmedi'} • ${reportDate(item['reviewed'])}',
                ),
              ] else if (key == 'completed')
                Text(decisionLabel(item['decision'])),
              if (key == 'correction') ...[
                Container(
                  color: const Color(0xfffff7df),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Yönetici Düzeltme Talebi',
                        style: TextStyle(
                          color: AppColors.warning,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'İlk gönderim • ${reportDate(item['firstSubmitted'])}',
                      ),
                      Text(
                        '${item['reviewer'] ?? 'Yetkili belirtilmedi'} • ${reportDate(item['reviewed'])}',
                      ),
                      if (item['version'] != null)
                        Text('Rapor sürümü ${item['version']}'),
                      Text(item['note'] ?? 'Açıklama bulunmuyor.'),
                    ],
                  ),
                ),
                if (revise != null &&
                    const {'YEREL_IADE', 'CRM_IADE'}.contains(item['decision']))
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.navy,
                    ),
                    onPressed: p.working ? null : () => revise!(item),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(
                      started ? 'Düzeltmeye Devam Et' : 'Düzeltmeleri Yap',
                    ),
                  ),
              ],
            ] else ...[
              if (item['cancelled'] != null)
                Text('İptal • ${reportDate(item['cancelled'])}'),
              if (item['cancelledBy'] != null) Text(item['cancelledBy']),
              if (item['reason'] != null) Text(item['reason']),
            ],
            if (started && item['currentNumber'] != null)
              Text(
                "Güncel rapor • ${item['currentNumber']} • v${item['currentVersion']} • ${switch (item['reportState']) {
                  'READY' => 'İmzaya Hazır',
                  'SIGNED' => 'İmzalandı',
                  _ => 'Taslak',
                }}",
              ),
            if (item['report'] != null)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('Servis Raporu • ${item['report']}'),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${historyTypes[item['type']] ?? item['title']} • Sürüm ${item['version']}',
                  ),
                  Text(
                    '${item['author'] ?? '—'} • ${reportDate(item['reportTime'])}',
                  ),
                  Text(item['assessment'] ?? 'Teknik değerlendirme yok'),
                  Text(
                    'Gönderim anındaki teslim • ${signatureLabels[item['submittedSignature']] ?? 'Kayıt yok'}',
                  ),
                  Text(decisionLabel(item['decision'])),
                ],
              ),
            if (item['submission'] != null)
              _HistorySection(p, id, false, review),
            _HistorySection(p, id, true, _event),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context, id),
                  child: const Text('Görev Detayı'),
                ),
                if (item['submission'] != null)
                  links(item)
                else if (key != 'cancelled')
                  const Text('Geçmiş rapor kopyası yok.'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const _events = {
  'GOREV_ATANDI': 'Görev atandı',
  'GOREV_BASLATILDI': 'Görev başlatıldı',
  'ARA_VERILDI': 'Ara verildi',
  'GOREVE_DEVAM_EDILDI': 'Göreve devam edildi',
  'ONAYA_GONDERILDI': 'Onaya gönderildi',
  'TEKRAR_GONDERILDI': 'Yeniden onaya gönderildi',
  'REVIZYON_BASLATILDI': 'Revizyon başlatıldı',
  'DUZELTME_ISTENDI': 'Düzeltme istendi',
  'GOREV_ONAYLANDI': 'Görev onaylandı',
  'GOREV_IPTAL_EDILDI': 'Görev iptal edildi',
  'BAKIM_UYGUNSUZLUK_GECMISI': 'Bakım uygunsuzluğu kaydedildi',
  'SERVIS_KONTROL_GECMISI': 'Servis kontrolü kaydedildi',
  'DOSYA_EKLENDI': 'Dosya eklendi',
  'DOSYA_SILINDI': 'Dosya silindi',
  'DOSYA_GUNCELLENDI': 'Dosya güncellendi',
  'REPORT': 'Servis raporu hazırlandı',
  'DECLARED': 'Teknisyen beyanı kaydedildi',
  'FORM': 'Teknik işlem kaydedildi',
  'SIGNED': 'Müşteri imzası alındı',
  'UNSIGNED': 'İmzasız girişim kaydedildi',
  'USE': 'Malzeme kullanımı',
  'PART': 'Parça değişimi',
  'NEED': 'Malzeme ihtiyacı',
  'UPDATE': 'Malzeme kaydı güncellendi',
  'REMOVE': 'Malzeme kaydı kaldırıldı',
};
Widget _event(ReportMap e) => Container(
  padding: const EdgeInsets.fromLTRB(12, 4, 0, 10),
  decoration: BoxDecoration(
    border: Border(
      left: BorderSide(
        width: 2,
        color: e['kind'] == 'DUZELTME_ISTENDI'
            ? AppColors.warning
            : AppColors.teal,
      ),
    ),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${_events[e['kind']] ?? 'Görev işlemi'}${e['ref'] == null ? '' : ' • v${e['ref']}'}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      Text(
        '${reportDate(e['moment'])} • ${e['actor'] ?? '—'}',
        style: const TextStyle(color: AppColors.muted),
      ),
      if (e['note'] != null) Text(e['note']),
    ],
  ),
);

class _HistorySection extends StatefulWidget {
  const _HistorySection(this.p, this.id, this.timeline, this.render);
  final ApprovalHistoryProvider p;
  final int id;
  final bool timeline;
  final Widget Function(ReportMap) render;
  @override
  State<_HistorySection> createState() => _SectionState();
}

class _SectionState extends State<_HistorySection> {
  final rows = <ReportMap>[];
  int page = 0;
  bool busy = false, failed = false, more = true;
  Future<void> load() async {
    if (busy || !more) return;
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final data = await widget.p.section(widget.id, widget.timeline, page);
      if (!mounted) return;
      rows.addAll((data['items'] as List).cast<ReportMap>());
      more = data['hasNext'];
      page++;
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(widget.timeline ? 'İşlem Geçmişi' : 'Değerlendirme Geçmişi'),
    subtitle: widget.timeline
        ? null
        : const Text(
            'Değerlendirmeyi Gör',
            style: TextStyle(color: AppColors.teal),
          ),
    tilePadding: EdgeInsets.zero,
    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
    onExpansionChanged: (open) {
      if (open && page == 0) load();
    },
    children: [
      ...rows.map(widget.render),
      if (busy)
        const LinearProgressIndicator()
      else if (failed) ...[
        Text(
          widget.timeline
              ? 'Görev geçmişi yüklenemedi.'
              : 'Yönetici değerlendirmesi görüntülenemedi.',
        ),
        TextButton(onPressed: load, child: const Text('Tekrar Dene')),
      ] else if (more)
        TextButton(onPressed: load, child: const Text('Daha Fazla Göster'))
      else if (rows.isEmpty)
        const Text('Kayıt bulunmuyor.'),
    ],
  );
}

class _Filters extends StatefulWidget {
  const _Filters(this.p);
  final ApprovalHistoryProvider p;
  @override
  State<_Filters> createState() => _FilterState();
}

class _FilterState extends State<_Filters> {
  late final values = {...widget.p.filters, 'status': widget.p.status};
  late final today = widget.p.data!.today;
  String? range;
  Widget dropdown(String key, String label, Map<String, String> options) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: values[key] ?? '',
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          items: [
            if (!options.containsKey('all'))
              const DropdownMenuItem(value: '', child: Text('Tümü')),
            for (final e in options.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: (value) {
            setState(() {
              if (value == null || value.isEmpty) {
                values.remove(key);
              } else {
                values[key] = value;
              }
            });
          },
        ),
      );
  Future<void> dates(String choice) async {
    DateTime start = switch (choice) {
      'Son 7 Gün' => DateTime(today.year, today.month, today.day - 6),
      'Son 30 Gün' => DateTime(today.year, today.month, today.day - 29),
      'Bu Ay' => DateTime(today.year, today.month),
      _ => today,
    };
    var end = today;
    if (choice == 'Özel Tarih Aralığı') {
      final result = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1900),
        lastDate: today,
        currentDate: today,
      );
      if (!mounted || result == null) return;
      start = result.start;
      end = result.end;
    }
    setState(() {
      range = choice;
      values['dateFrom'] = taskDateParameter(start);
      values['dateTo'] = taskDateParameter(end);
    });
  }

  Future<void> choose(String key, String label) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _Options(widget.p, key, label),
    );
    if (!mounted || result == null) return;
    setState(() {
      if (result.isEmpty) {
        values.remove(key);
      } else {
        values[key] = result;
      }
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Görevleri Filtrele',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final choice in [
              'Bugün',
              'Son 7 Gün',
              'Son 30 Gün',
              'Bu Ay',
              'Özel Tarih Aralığı',
            ])
              ChoiceChip(
                label: Text(choice),
                selected: range == choice,
                onSelected: (_) => dates(choice),
              ),
          ],
        ),
        if (values['dateFrom'] != null)
          TextButton(
            onPressed: () => setState(() {
              range = null;
              values.remove('dateFrom');
              values.remove('dateTo');
            }),
            child: Text("${values['dateFrom']} – ${values['dateTo']} ×"),
          ),
        dropdown('type', 'Görev Türü', historyTypes),
        dropdown('status', 'Görev Durumu', historyLabels),
        dropdown('signature', 'Müşteri İmza Durumu', signatureLabels),
        for (final e in const {
          'customerId': 'Müşteri',
          'elevatorId': 'Asansör',
        }.entries)
          ListTile(
            title: Text(e.value),
            trailing: Text(values[e.key] ?? 'Tümü'),
            onTap: () => choose(e.key, e.value),
          ),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, <String, String>{}),
          child: const Text('Filtreleri Temizle'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, values),
          child: const Text('Filtreleri Uygula'),
        ),
      ],
    ),
  );
}

class _Options extends StatefulWidget {
  const _Options(this.p, this.field, this.label);
  final ApprovalHistoryProvider p;
  final String field, label;
  @override
  State<_Options> createState() => _OptionsState();
}

class _OptionsState extends State<_Options> {
  String term = '';
  late Future<List<int>> items = widget.p.options(widget.field, term);
  void load() => setState(() => items = widget.p.options(widget.field, term));
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      16,
      16,
      16,
      MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          keyboardType: TextInputType.number,
          maxLength: 19,
          decoration: InputDecoration(
            labelText: '${widget.label} numarası',
            suffixIcon: IconButton(
              onPressed: load,
              icon: const Icon(Icons.search),
            ),
          ),
          onChanged: (v) => term = v,
          onSubmitted: (_) => load(),
        ),
        ListTile(
          title: const Text('Tümü'),
          onTap: () => Navigator.pop(context, ''),
        ),
        Flexible(
          child: FutureBuilder<List<int>>(
            future: items,
            builder: (context, s) {
              if (s.hasError) {
                return TextButton(
                  onPressed: load,
                  child: const Text('Tekrar Dene'),
                );
              }
              if (!s.hasData) return const LinearProgressIndicator();
              if (s.data!.isEmpty) return const Text('Sonuç Bulunamadı');
              return ListView(
                shrinkWrap: true,
                children: [
                  for (final id in s.data!)
                    ListTile(
                      title: Text('${widget.label} #$id'),
                      onTap: () => Navigator.pop(context, '$id'),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}
