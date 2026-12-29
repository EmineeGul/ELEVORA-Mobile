import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/delivery.dart';
import '../../models/service_report.dart';
import '../../providers/delivery_provider.dart';
import '../../repositories/task_detail_repository.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/report_sections.dart';
import '../../widgets/signature_pad.dart';
import '../../widgets/task_operation_widgets.dart';
import 'task_detail_sections.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen(this.id, this.repository, this.report, {super.key});
  final int id;
  final DeliveryRepository repository;
  final ServiceReport report;
  @override
  State<DeliveryScreen> createState() => _DeliveryState();
}

class _DeliveryState extends State<DeliveryScreen> {
  late final p = DeliveryProvider(widget.id, widget.repository, widget.report);
  ServiceReport get r => widget.report;
  var pad = GlobalKey<SignaturePadState>();
  int padGeneration = 0;
  bool leaving = false;
  final reasonSection = GlobalKey();
  String? savedMessage;
  @override
  void initState() {
    super.initState();
    p.addListener(_session);
    p.load();
  }

  void _session() {
    if (padGeneration != p.generation) {
      padGeneration = p.generation;
      pad = GlobalKey<SignaturePadState>();
    }
    if (p.expired && mounted) Navigator.pop(context, 'sessionExpired');
  }

  @override
  void dispose() {
    p.dispose();
    super.dispose();
  }

  Future<void> _leave([Object? target]) async {
    if (p.busy || leaving) return;
    leaving = true;
    try {
      if (p.dirty) {
        final save = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            scrollable: true,
            title: const Text('Kaydedilmemiş değişiklikler'),
            content: const Text(
              'Taslak yalnızca form bilgilerini saklar. Çizim ve müşteri onayı kaydedilmez.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('İşleme Dön'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Kaydetmeden Çık'),
              ),
              if (p.editable)
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('Taslak Kaydet ve Çık'),
                ),
            ],
          ),
        );
        if (save == null || !mounted || save && !await _save(true)) return;
      }
      if (mounted) Navigator.pop(context, target);
    } finally {
      leaving = false;
    }
  }

  Future<bool> _save(bool draft) async {
    if (p.busy) return false;
    if (draft && (p.ink || p.accepted || p.data!.ready)) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          scrollable: true,
          title: const Text('Taslak kaydedilsin mi?'),
          content: const Text(
            'Çizim ve müşteri beyanı kaydedilmez. Mevcut teslim geçmişte kalır. Göndermek için yeniden imza veya gerekçe gerekir.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return false;
    }
    final saved = await p.save(
      draft: draft,
      draw: () => pad.currentState!.png(),
    );
    if (saved && mounted) {
      setState(() {
        savedMessage = draft
            ? 'Taslak kaydedildi.'
            : p.unsigned
            ? 'İmzasız girişim kaydedildi.'
            : 'İmza kaydedildi.';
      });
    }
    return saved;
  }

  Future<void> _submit() async {
    if (!p.canSubmit || !await confirmTaskSubmission(context, []) || !mounted) {
      return;
    }
    if (await p.submit() && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yönetici Onayı Bekleniyor')),
      );
      Navigator.pop(context, 'submitted');
    }
  }

  Future<void> _image() async {
    final bytes = await p.image();
    if (bytes == null || !mounted) return;
    final provider = MemoryImage(bytes);
    try {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Kayıtlı müşteri imzası'),
          content: Image(image: provider),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Kapat'),
            ),
          ],
        ),
      );
    } finally {
      await provider.evict();
    }
  }

  void _preview() => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Servis Raporu')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TaskOperationCard(
                  '${r.draft['number']} • Sürüm ${r.draft['version']}',
                  [
                    Text(r.draft['description'] ?? ''),
                    Text(r.draft['recommendations'] ?? ''),
                    for (final s in r.draft['suggestions'] ?? [])
                      Text(
                        const {
                              'MONITOR': 'Takip kontrolü',
                              'SERVICE': 'Ek teknik müdahale',
                              'PART': 'Yedek parça temini',
                              'SAFETY': 'Güvenlik uyarısı',
                              'NONE': 'Ek öneri bulunmuyor',
                            }[s] ??
                            'Diğer',
                      ),
                  ],
                ),
                TaskDetailSummary(r.detail),
                ReportSections(r, preview: true),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _field(String key, String label, int limit, {int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: TextFormField(
          key: ValueKey((key, p.generation)),
          initialValue: p.fields[key] as String?,
          maxLength: limit,
          maxLines: lines,
          keyboardType: key == 'phone' ? TextInputType.phone : null,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            counterText: '',
          ),
          onChanged: (v) => p.edit(key, v),
        ),
      );
  Widget _select(
    String key,
    String label,
    List<String> values, {
    Map<String, String>? labels,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: DropdownButtonFormField<String>(
      key: ValueKey((key, p.generation)),
      isExpanded: true,
      initialValue: p.fields[key] as String?,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final value in values)
          DropdownMenuItem(
            value: value,
            child: Text(
              labels?[value] ?? value,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null) p.edit(key, v);
      },
    ),
  );

  List<Widget> _form(Delivery d) {
    final evidence = {
      for (final f in r.rows('attachments'))
        f['id'].toString(): f['name'].toString(),
    };
    return [
      if (!p.unsigned)
        TaskOperationCard('Teslim Alan Kişi', [
          _field('name', 'Ad Soyad *', 200),
          _select('authority', 'Görevi / Yetkisi *', authorities),
          if (p.fields['authority'] == authorities.last)
            _field('other', 'Yetki açıklaması *', 250),
          _field('phone', 'Telefon (isteğe bağlı)', 32),
        ]),
      TaskOperationCard('Teslim ve İmza Durumu', [
        if (p.signatureRequired)
          const Text('İmzalanan rapor değişti. Yeni sürüm için müşteri imzası gerekiyor.'),
        for (final flag in [false, if (!p.signatureRequired) true])
          ListTile(
            contentPadding: EdgeInsets.zero,
            selected: p.unsigned == flag,
            selectedTileColor: AppColors.teal.withValues(alpha: 0.08),
            leading: Icon(
              p.unsigned == flag
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
            ),
            title: Text(
              flag ? 'İmza Almadan Devam Et' : 'Müşteri imzası alınacak',
            ),
            onTap: () {
              if (p.unsigned != flag) p.edit('unsigned', flag);
            },
          ),
      ]),
      const TaskOperationCard('Kişisel Veriler Hakkında', [
        Text(
          'Teslim bilgileri ve varsa imza, servis raporunun teslim sürecini kaydetmek için işlenir. Kurum onaylı bilgilendirme metni henüz sağlanmadı.',
        ),
      ]),
      if (p.unsigned)
        TaskOperationCard('İmzasız Teslim Girişimi', [
          const Text('Bu girişim müşteri onayı veya başarılı teslim sayılmaz.'),
          KeyedSubtree(
            key: reasonSection,
            child: _select('reason', 'İmza alınamama nedeni *', reasons),
          ),
          _field('explanation', 'Gerekçe açıklaması *', 1000, lines: 3),
          if (evidence.isNotEmpty)
            _select(
              'evidenceId',
              'İlgili dosya (isteğe bağlı)',
              evidence.keys.toList(),
              labels: evidence,
            ),
          FilledButton(
            onPressed: p.canSave ? () => _save(false) : null,
            child: const Text('Girişimi Kaydet'),
          ),
        ])
      else ...[
        TaskOperationCard('Müşteri Teslim Beyanı', [
          Text(d.raw['declaration'] ?? ''),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: p.accepted,
            onChanged: (v) => p.edit('accepted', v ?? false),
            title: const Text(
              'Yukarıdaki teslim beyanını okudum ve onaylıyorum.',
            ),
          ),
          const Text(
            'Bu beyan yönetici onayı veya asansör uygunluk belgesi yerine geçmez.',
          ),
        ]),
        TaskOperationCard('Dijital İmza', [
          const Text('Lütfen aşağıdaki alana parmağınızla imza atınız.'),
          const SizedBox(height: 8),
          KeyedSubtree(
            key: ValueKey(p.generation),
            child: SignaturePad((v) => p.edit('ink', v), key: pad),
          ),
          const Divider(),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: () => pad.currentState?.clear(),
                child: const Text('İmzayı Temizle'),
              ),
              FilledButton(
                onPressed: p.canSave ? () => _save(false) : null,
                child: const Text('İmzayı Kaydet'),
              ),
            ],
          ),
          const Text(
            'Taslak çizimi ve müşteri beyanını saklamaz. İmza yenilenirse müşteri beyanı tekrar onaylanmalıdır.',
          ),
        ]),
      ],
      TaskOperationCard('Müşteri Görüşü ve Açıklaması', [
        _field('comment', p.unsigned ? 'Ek görüş (gerekçe yerine geçmez)' : 'İsteğe bağlı', 2000, lines: 3),
        const Text(
          'Bilgileri değiştirirseniz teslim kaydını yeniden doğrulayın.',
        ),
      ]),
    ];
  }

  Widget _content(Delivery d) {
    final checks = {...d.checks};
    if (r.ready && (p.unsigned || p.dirty && d.fields['unsigned'] == true)) {
      checks.remove('Müşteri imzası');
      checks.remove('İmzasız gönderim gerekçesi');
      if (p.unsigned) {
        checks['Teslim alan kişi bilgileri'] = null;
        checks['Müşteri teslim beyanı'] = null;
        checks['İmzasız gönderim gerekçesi'] = p.reasonError == null;
      } else {
        checks['Teslim alan kişi bilgileri'] = false;
        checks['Müşteri teslim beyanı'] = false;
        checks['Müşteri imzası'] = false;
      }
    }
    final t = r.detail.item.task;
    final f = d.fields;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportSteps(r, signed: d.signed, delivery: true),
          TaskDetailSummary(r.detail),
          TaskOperationCard('Görev Bilgileri', [
            Text('Müşteri · ${t.customerId ?? "Belirtilmedi"}'),
            const Text('Bina bilgisi bulunmuyor'),
            Text('Asansör · ${t.elevatorId ?? "Belirtilmedi"}'),
            Text('Görev tarihi · ${reportDate(t.scheduled)}'),
          ]),
          TaskOperationCard(
            '${r.draft['number'] ?? 'Rapor bulunamadı'} • Sürüm ${r.draft['version']}',
            [
              Text(switch (t.type) {
                'bakim' => 'Bakım raporu',
                'ariza' => 'Arıza raporu',
                _ => 'Servis ve kontrol raporu',
              }),
              Text(
                'Hazırlayan · ${r.content['technician'] ?? r.draft['author'] ?? 'Belirtilmedi'}',
              ),
              Text(
                'Çalışma süresi · ${Duration(milliseconds: r.content['milliseconds'] ?? r.detail.milliseconds).toString().split('.').first}',
              ),
              Text('Rapor doğrulaması · %${r.readiness['percent']}'),
              Text(
                'Teknik durum · ${r.content['assessment'] ?? 'Belirtilmedi'}',
              ),
              for (final issue in r.issues)
                Text(
                  '${r.title(issue['itemId'])} • ${issue['severity'] == 'CRITICAL' ? 'Kritik uygunsuzluk' : 'Başarısız kontrol'}',
                  style: const TextStyle(color: AppColors.error),
                ),
              for (final error in r.errors) Text(error),
              Wrap(
                children: [
                  TextButton(
                    onPressed: _preview,
                    child: const Text('Raporu Görüntüle'),
                  ),
                  if (r.editable)
                    TextButton(
                      onPressed: _leave,
                      child: const Text('Raporu Düzenle'),
                    ),
                ],
              ),
            ],
          ),
          if (d.changed || d.ready || d.signed)
            TaskOperationCard(d.label, [
              if (d.signed)
                OutlinedButton(
                  onPressed: _image,
                  child: const Text('İmzayı Görüntüle'),
                ),
            ]),
          if (r.ready)
            ..._form(d)
          else if (!r.historical)
            const Text('Rapor imzaya hazır değil.'),
          TaskOperationCard('Teslim Kayıt Bilgileri', [
            Text('${t.number} • ${r.draft['number']} • v${r.draft['version']}'),
            Text(d.label),
            if (d.signed) ...[
              Text('${f['name']} • ${f['authority']}'),
              Text('Teslim · ${reportDate(d.raw['deliveredAt'])}'),
              Text('İmza · ${reportDate(d.raw['signedAt'])}'),
            ] else if (d.raw['attemptedAt'] != null) ...[
              Text('Girişim · ${reportDate(d.raw['attemptedAt'])}'),
              Text('${f['reason']} • ${f['explanation']}'),
            ],
            if (f['comment'] != null) Text(f['comment'].toString()),
          ]),
          TaskOperationCard('Gönderim Öncesi Kontrol', [
            for (final e in checks.entries)
              Row(
                children: [
                  Icon(
                    e.value == true
                        ? Icons.check_circle
                        : e.value == null
                        ? Icons.remove_circle_outline
                        : Icons.warning_amber,
                    color: e.value == true ? AppColors.teal : AppColors.muted,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: Text(e.key)),
                  Flexible(
                    child: Text(
                      e.value == null
                          ? 'Uygulanmaz'
                          : e.value == true
                          ? 'Tamamlandı'
                          : 'Bekliyor',
                    ),
                  ),
                ],
              ),
            if (p.reasonError != null && r.ready)
              TextButton(
                onPressed: () => Scrollable.ensureVisible(reasonSection.currentContext!),
                child: Text(p.reasonError!),
              )
            else if (p.unsigned && p.canSubmit && (p.dirty || !d.ready))
              const Text('Gönderdiğinizde imza alınmama gerekçesi kaydedilir.')
            else if (p.dirty)
              const Text(
                'Kontroller son kayda aittir. Değişiklikler kaydedilmedi.',
              ),
          ]),
          const TaskOperationCard('Yönetici Onayı', [
            Text(
              'Nihai gönderim çalışma süresini durdurur. Görev yönetici değerlendirmesine iletilir.',
            ),
          ]),
        ],
      ),
    );
  }

  Widget _actions() {
    final buttons = [
      OutlinedButton(
        onPressed: p.editable && p.dirty ? () => _save(true) : null,
        child: const Text('Taslak Kaydet', textAlign: TextAlign.center),
      ),
      FilledButton(
        onPressed: p.canSubmit ? _submit : null,
        child: const Text(
          'Yönetici Onayına Gönder',
          textAlign: TextAlign.center,
        ),
      ),
    ];
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return Row(
        children: [for (final button in buttons) Expanded(child: button)],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: buttons,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: p,
    builder: (context, _) => PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: AppShell(
        tab: AppTab.tasks,
        onSelected: _leave,
        pages: const [],
        appBar: ElevoraAppBar(
          title: 'Müşteri İmzası',
          unread: r.detail.unread,
          onBack: _leave,
          onNotifications: () => _leave('notifications'),
        ),
        detail: Column(
          children: [
            if (p.busy) const LinearProgressIndicator(),
            Expanded(
              child: AbsorbPointer(
                absorbing: p.busy,
                child: p.data == null
                    ? Center(
                        child: p.busy
                            ? const CircularProgressIndicator()
                            : TextButton(
                                onPressed: p.stale ? _leave : p.load,
                                child: Text(
                                  p.stale ? 'Rapora Dön' : 'Tekrar Dene',
                                ),
                              ),
                      )
                    : p.stale
                    ? Center(
                        child: TextButton(
                          onPressed: _leave,
                          child: const Text('Rapora Dön'),
                        ),
                      )
                    : _content(p.data!),
              ),
            ),
            if (p.error != null)
              Text(p.error!, style: const TextStyle(color: AppColors.error)),
            if (savedMessage != null && !p.dirty && !p.busy && p.error == null)
              Text(savedMessage!, style: const TextStyle(color: AppColors.teal)),
            if (r.editable && p.data != null && !p.stale)
              Material(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: _actions(),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
