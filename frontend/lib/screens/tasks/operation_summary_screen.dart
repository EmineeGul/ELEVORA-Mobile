import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/service_report.dart';
import '../../providers/report_provider.dart';
import '../../repositories/task_detail_repository.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/report_sections.dart';
import '../../widgets/task_operation_widgets.dart';
import 'attachment_screen.dart';
import 'delivery_screen.dart';
import 'material_management_screen.dart';
import 'task_detail_sections.dart';

class OperationSummaryScreen extends StatefulWidget {
  const OperationSummaryScreen(this.id, this.repository, {super.key,this.finish=false});
  final bool finish;
  final int id;
  final ReportRepository repository;
  @override
  State<OperationSummaryScreen> createState() => _SummaryState();
}

class _SummaryState extends State<OperationSummaryScreen> {
  late final p = ReportProvider(widget.id, widget.repository);
  @override
  void initState() {
    super.initState();
    p.addListener(_session);
    p.load().then((ok){
      if(mounted && ok && widget.finish && p.data!.ready){
        WidgetsBinding.instance.addPostFrameCallback((_){
          if(mounted && ModalRoute.of(context)?.isCurrent==true) _delivery();
        });
      }
    });
  }

  final validation = GlobalKey(),
      description = GlobalKey(),
      declaration = GlobalKey();
  bool leaving = false;

  void _session() {
    if (p.expired && mounted) Navigator.pop(context, 'sessionExpired');
  }

  @override
  void dispose() {
    p.dispose();
    super.dispose();
  }

  Future<void> _leave([Object? result]) async {
    if (p.busy || leaving) return;
    leaving = true;
    try {
      if (p.dirty) {
        final save = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            scrollable: true,
            title: const Text('Kaydedilmemiş Rapor'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('İşleme Dön'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Kaydetmeden Çık'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Taslak Kaydet ve Çık'),
              ),
            ],
          ),
        );
        if (save == null || !mounted || save && !await p.save()) return;
      }
      if (mounted) Navigator.pop(context, result);
    } finally {
      leaving = false;
    }
  }

  Future<void> _resource(bool material) async {
    final Object repo = widget.repository;
    if (repo is! TaskResources || p.busy) return;
    if (p.dirty && !await p.save()) return;
    if (!mounted) return;
    final detail = p.data!.detail;
    final files = repo.attachments(widget.id);
    final dynamic result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => material
            ? MaterialManagementScreen(detail, repo.materials(widget.id), files)
            : AttachmentScreen(detail, files),
      ),
    );
    if (!mounted) return;
    if (result?.target != null) {
      await _leave(result.target);
      return;
    }
    await p.load();
  }

  void _scroll(GlobalKey key) {
    final c = key.currentContext;
    if (c != null) {
      Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 280));
    }
  }

  Future<void> _send() async {
    if (p.busy) return;
    if (p.dirty && !await p.save()) return;
    if (!mounted) return;
    if (!p.data!.ready) {
      _scroll(validation);
      final missing = p.data!.sections.entries
          .where((entry) => entry.value == false)
          .map((entry) => entry.key)
          .toList();
      if (missing.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Eksik bilgiler — ${missing.join(', ')}')),
        );
      }
      return;
    }
    await _delivery();
  }

  Future<void> _delivery() async {
    final repo = widget.repository;
    if (repo is! DeliveryRepository) return;
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute<Object>(
        builder: (_) => DeliveryScreen(widget.id, repo, p.data!),
      ),
    );
    if (!mounted) return;
    if (result != null) {
      Navigator.pop(context, result);
      return;
    }
    await p.load();
  }

  Future<void> _preview() async {
    if (p.dirty && !await p.save()) return;
    if (!mounted || !await p.load(preview: true) || !mounted) return;
    final r = p.data!;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Servis Raporu Ön İzleme')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                TaskOperationCard('ELEVORA  •  Servis Raporu', [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Image.asset(
                      'assets/images/elevora_logo.png',
                      width: 112,
                    ),
                  ),
                  Text(
                    r.historical ? 'Gönderilmiş rapor' : 'TASLAK',
                    style: const TextStyle(color: AppColors.warning),
                  ),
                  ..._metadata(r),
                ]),
                TaskDetailSummary(r.detail),
                ReportSections(r, resources: _resources, preview: true),
                TaskOperationCard('Servis Raporu Açıklaması', [
                  Text(p.description.isEmpty ? 'Belirtilmedi' : p.description),
                ]),
                TaskOperationCard('Müşteriye İletilecek Öneriler', [
                  for (final s in p.suggestions)
                    Text(suggestions[s] ?? 'Diğer'),
                  Text(p.recommendations),
                ]),
                TaskOperationCard('Doğrulama', [
                  Text(
                    p.declared
                        ? 'Teknisyen beyanı kaydedildi'
                        : 'Teknisyen beyanı yok',
                  ),
                  Text(switch (r.content['deliveryStatus']) {
                    'SIGNED' => 'Müşteri imzası kaydedildi.',
                    'UNSIGNED' => 'İmzasız girişim • Teslim onaylanmadı',
                    _ => 'Geçerli müşteri imzası yok.',
                  }),
                  Text(
                    r.detail.item.approval == 'YEREL_ONAY'
                        ? 'Yönetici onayladı'
                        : 'Yönetici onayı bulunmuyor.',
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TaskResources? get _resources {
    final Object repo = widget.repository;
    return repo is TaskResources ? repo : null;
  }

  List<Widget> _metadata(ServiceReport r) => [
    Text(switch (r.detail.item.task.type) {
      'bakim' => 'Bakım raporu',
      'ariza' => 'Arıza raporu',
      _ => 'Servis ve kontrol raporu',
    }),
    Text(r.draft['number'] ?? 'Rapor numarası henüz oluşmadı'),
    Text('Sürüm · ${r.draft['version'] ?? '—'}'),
    Text(
      'Hazırlayan · ${r.draft['author'] == null ? 'Belirtilmedi' : r.content['technician'] ?? 'Belirtilmedi'}',
    ),
    Text('Rapor tarihi · ${reportDate(r.draft['savedAt'])}'),
    Text(
      r.historical
          ? 'Gönderildi · ${reportDate(r.raw['submittedAt'])}'
          : 'Taslak',
    ),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: p,
    builder: (context, _) => PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: AppShell(
        tab: AppTab.tasks,
        onSelected: _leave,
        pages: const [],
        appBar: ElevoraAppBar(
          title: 'İşlem Özeti ve Rapor',
          unread: p.data?.detail.unread ?? 0,
          onBack: _leave,
          onNotifications: () => _leave('notifications'),
        ),
        detail: p.data == null
            ? Center(
                child: p.busy
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(p.error ?? 'Rapor bulunamadı'),
                          TextButton(
                            onPressed: p.load,
                            child: const Text('Tekrar Dene'),
                          ),
                        ],
                      ),
              )
            : _body(p.data!),
      ),
    ),
  );
  Widget _body(ServiceReport r) {
    final edit = r.editable;
    final percent = r.readiness['percent'] as int?;
    return Column(
      children: [
        if (p.busy) const LinearProgressIndicator(),
        Expanded(
          child: AbsorbPointer(
            absorbing: p.busy,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReportSteps(r),
                  if (r.historical && r.content['deliveryStatus'] != null)
                    OutlinedButton(
                      onPressed: _delivery,
                      child: const Text('Teslim Kaydı'),
                    ),
                  if (r.content['deliveryStatus'] == 'INVALID')
                    const Text(
                      'Rapor değişti. Yeniden imza alın.',
                      style: TextStyle(color: AppColors.warning),
                    ),
                  TaskDetailSummary(r.detail),
                  if (percent != null)
                    TaskOperationCard('Rapor Hazırlık Durumu', [
                      Text(
                        'Müşteri · ${r.detail.item.task.customerId ?? 'Belirtilmedi'}   Asansör · ${r.detail.item.task.elevatorId ?? 'Belirtilmedi'}',
                      ),
                      Text(
                        'Görev tarihi · ${reportDate(r.detail.item.task.scheduled)}',
                      ),
                      Text(
                        '%$percent • ${r.sections.values.where((v) => v == true).length}/${r.sections.length} bölüm',
                      ),
                      LinearProgressIndicator(
                        value: percent / 100,
                        color: AppColors.teal,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      if (p.dirty)
                        const Text(
                          'Son kayıt gösteriliyor. Değişiklikleri kaydedin.',
                        ),
                      if (percent < 100)
                        TextButton(
                          onPressed: () => _scroll(validation),
                          child: const Text('Eksik Bilgileri Gör'),
                        ),
                    ])
                  else
                    const TaskOperationCard('Geçmiş gönderim', [
                      Text('Bu gönderimde ayrı bir servis raporu bulunmuyor.'),
                    ]),
                  ReportSections(
                    r,
                    resources: _resources,
                    technical: () => _leave('technical'),
                    materials: edit ? () => _resource(true) : null,
                    files: edit ? () => _resource(false) : null,
                  ),
                  TaskOperationCard(
                    'Servis Raporu Açıklaması',
                    key: description,
                    [_field(true, edit)],
                  ),
                  TaskOperationCard('Müşteriye İletilecek Öneriler', [
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final e in suggestions.entries)
                          if (edit || p.suggestions.contains(e.key))
                            FilterChip(
                              label: Text(
                                e.value,
                                style: TextStyle(
                                  color: e.key == 'SAFETY'
                                      ? AppColors.error
                                      : AppColors.navy,
                                ),
                              ),
                              selected: p.suggestions.contains(e.key),
                              onSelected:
                                  !edit ||
                                      e.key == 'NONE' &&
                                          p.recommendations.trim().isNotEmpty
                                  ? null
                                  : (_) => p.edit(option: e.key),
                            ),
                      ],
                    ),
                    _field(false, edit),
                  ]),
                  if (percent != null)
                    TaskOperationCard(
                      'Rapor Doğrulama Kontrol Listesi',
                      key: validation,
                      [
                        for (final e in r.sections.entries)
                          Row(
                            children: [
                              Icon(
                                e.value
                                    ? Icons.check_circle_outline
                                    : Icons.error_outline,
                                size: 18,
                                color: e.value
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                              const SizedBox(width: 6),
                              Expanded(child: Text(e.key)),
                              if (!e.value && edit)
                                TextButton(
                                  onPressed: () {
                                    if (e.key == 'Teknisyen beyanı') {
                                      _scroll(declaration);
                                    } else if (e.key == 'Zorunlu fotoğraflar') {
                                      _resource(false);
                                    } else if (e.key ==
                                        'Servis raporu açıklaması') {
                                      _scroll(description);
                                    } else {
                                      _leave('technical');
                                    }
                                  },
                                  child: const Text('Tamamla'),
                                ),
                            ],
                          ),
                        for (final e in r.errors)
                          Text(
                            e,
                            style: const TextStyle(color: AppColors.error),
                          ),
                        if (!r.sections.containsKey('Zorunlu fotoğraflar'))
                          const Text('Zorunlu kanıt · Uygulanamaz'),
                        if (r.rows('materials').isEmpty)
                          const Text('Malzeme kaydı · Uygulanamaz'),
                        if (p.dirty)
                          const Text('Değişiklikler için doğrulama gerekiyor.'),
                      ],
                    ),
                  TaskOperationCard('Teknisyen Beyanı', key: declaration, [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: p.declared,
                      onChanged: edit ? (v) => p.edit(declaration: v) : null,
                      title: const Text(
                        'Görev kapsamında gerçekleştirdiğim işlemleri, kullanılan malzemeleri ve teknik değerlendirmeleri kontrol ettim. Rapordaki bilgilerin gerçekleştirdiğim işlemleri doğru şekilde yansıttığını onaylıyorum.',
                      ),
                    ),
                    if (p.declared && !p.dirty)
                      Text(reportDate(r.draft['declaredAt'])),
                  ]),
                  TaskOperationCard('Servis Raporu Ön İzleme', [
                    ..._metadata(r),
                    OutlinedButton.icon(
                      onPressed: _preview,
                      icon: const Icon(Icons.visibility_outlined),
                      label: const Text('Raporu Ön İzle'),
                    ),
                  ]),
                  TaskOperationCard('Kayıt Durumu', [
                    Text(
                      p.dirty
                          ? 'Kaydedilmemiş değişiklikler var'
                          : r.historical
                          ? 'Salt okunur'
                          : r.draft['savedAt'] == null
                          ? 'Henüz kaydedilmedi'
                          : 'Kaydedildi · ${reportDate(r.draft['savedAt'])}',
                    ),
                  ]),
                  const Card(
                    color: Color(0xffe1f5f4),
                    child: Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'Bu rapor resmi periyodik kontrol belgesi değildir. Teknisyen beyanı müşteri imzası veya yönetici onayı yerine geçmez.',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (p.error != null && !p.busy)
          Material(
            color: AppColors.white,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    p.error!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    if (p.dirty && !await _discard()) return;
                    if (mounted) await p.load();
                  },
                  child: const Text('Yenile'),
                ),
              ],
            ),
          ),
        if (edit)
          Material(
            color: AppColors.white,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: p.busy
                          ? null
                          : () async {
                              if (await p.save() && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Rapor taslağı kaydedildi.'),
                                  ),
                                );
                              }
                            },
                      child: const Text(
                        'Taslak Kaydet',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: p.busy ? null : _send,
                      child: const Text(
                        'Müşteri İmzası',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<bool> _discard() async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Kaydedilmemiş değişiklikler silinsin mi?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Yenile'),
            ),
          ],
        ),
      ) ??
      false;
  Widget _field(bool main, bool editable) => TextFormField(
    key: ValueKey((main, p.generation)),
    readOnly: !editable,
    initialValue: main ? p.description : p.recommendations,
    maxLength: 2000,
    minLines: 3,
    maxLines: 7,
    keyboardType: TextInputType.multiline,
    onChanged: (v) => main ? p.edit(text: v) : p.edit(notes: v),
    decoration: InputDecoration(
      border: const OutlineInputBorder(),
      hintText: !editable
          ? 'Belirtilmedi'
          : main
          ? 'Gerçekleştirilen işlemleri ve teknik değerlendirmelerinizi açıklayınız...'
          : 'İsteğe bağlı öneriler',
    ),
  );
}

const suggestions = {
  'MONITOR': 'Takip kontrolü',
  'SERVICE': 'Ek teknik müdahale',
  'PART': 'Yedek parça temini',
  'SAFETY': 'Güvenlik uyarısı',
  'NONE': 'Ek öneri bulunmuyor',
};
