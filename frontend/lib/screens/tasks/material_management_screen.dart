import 'package:flutter/material.dart';
import '../../core/utils/turkish_search.dart';
import '../../models/task_detail.dart';
import '../../providers/material_management_provider.dart';
import '../../repositories/material_repository.dart';
import '../../repositories/attachment_repository.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/attachment_preview.dart';
import '../../widgets/dashboard_task_cards.dart';
import '../../widgets/material_entry_form.dart';
import '../../widgets/task_operation_widgets.dart';

class MaterialManagementScreen extends StatefulWidget {
  const MaterialManagementScreen(
    this.detail,
    this.repo,
    this.photos, {
    super.key,
  });
  final TaskDetail detail;
  final MaterialRepository repo;
  final AttachmentRepository photos;
  @override
  State<MaterialManagementScreen> createState() =>
      _MaterialManagementScreenState();
}

class _MaterialManagementScreenState extends State<MaterialManagementScreen> {
  late final p = MaterialManagementProvider(widget.repo)..load();
  final search = TextEditingController();
  bool? wantsNeed;
  @override
  void dispose() {
    search.dispose();
    p.dispose();
    super.dispose();
  }

  Future<void> leave([Object? target]) async {
    if (p.busy) return;
    if (p.pending != null) {
      final save = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Kaydedilmemiş değişiklikler var'),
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
              child: const Text('Kaydet ve Çık'),
            ),
          ],
        ),
      );
      if (save == null || save && !await p.load()) return;
    }
    if (mounted) {
      Navigator.pop(context, (
        summary: p.data == null ? null : p.summary,
        target: target,
      ));
    }
  }

  Future<Fields?> selectCatalog() async {
    String term = '', category = '';
    final list = p.catalog.where((r) => r['active'] == true).toList();
    return showModalBottomSheet<Fields>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => StatefulBuilder(
        builder: (c, change) => Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.viewInsetsOf(c).bottom,
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text('Malzeme Seç', style: Theme.of(c).textTheme.titleLarge),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Malzeme adı veya stok kodu ara...',
                ),
                onChanged: (v) => change(() => term = turkishSearchKey(v)),
              ),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: category,
                items: [
                  for (final name in <String>{
                    '',
                    for (final row in list) row['category'],
                  })
                    DropdownMenuItem(
                      value: name,
                      child: Text(name.isEmpty ? 'Tüm kategoriler' : name),
                    ),
                ],
                onChanged: (v) => change(() => category = v!),
              ),
              if (list.isEmpty) const Text('Aktif malzeme bulunamadı.'),
              for (final r in list)
                if ((category.isEmpty || category == r['category']) &&
                    turkishSearchKey(
                      "${r['name']} ${r['code']}",
                    ).contains(term))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(r['name']),
                    subtitle: Text(
                      "${r['code']} · ${r['category']} · ${r['unit']}\nStok bilgisi alınamadı",
                    ),
                    trailing: const Icon(Icons.add_circle_outline),
                    onTap: () => Navigator.pop(c, r),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> edit(String kind, [Fields? row]) async {
    final catalog = row == null ? await selectCatalog() : p.catalogOf(row);
    if (!mounted || catalog == null) return;
    final command = await showModalBottomSheet<Fields>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => MaterialEntryForm(p, catalog, kind, row, widget.photos),
    );
    if (command != null && mounted) await p.load(command);
  }

  Future<void> remove(Fields r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Malzeme Kaydını Sil'),
        content: Text(
          r['kind'] == 'PART'
              ? 'Değişim ve bağlı kullanım kaldırılacak. Fotoğraflar ve geçmiş korunacak.'
              : 'Bu kaydı kaldırmak istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await p.load({
        'kind': r['kind'],
        'catalogId': r['catalogId'],
        'id': r['id'],
        'remove': true,
      });
    }
  }

  Future<void> filters() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, change) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: p.category,
              items: [
                for (final name in <String>{
                  '',
                  for (final r in p.catalog) r['category'],
                })
                  DropdownMenuItem(
                    value: name,
                    child: Text(name.isEmpty ? 'Tüm kategoriler' : name),
                  ),
              ],
              onChanged: (v) => p.category = v!,
            ),
            DropdownButtonFormField<int>(
              initialValue: p.sort,
              items: [
                for (final e in ['En yeni', 'Malzeme adı', 'Kategori'].indexed)
                  DropdownMenuItem(value: e.$1, child: Text(e.$2)),
              ],
              onChanged: (v) => p.sort = v!,
            ),
            TextButton(
              onPressed: () async {
                final d = await showDatePicker(
                  context: c,
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );
                if (c.mounted) change(() => p.day = d);
              },
              child: Text(
                p.day?.toString().substring(0, 10) ?? 'Eklenme tarihi',
              ),
            ),
            TextButton(
              onPressed: () {
                p.category = p.query = p.kind = '';
                search.clear();
                p.day = null;
                p.sort = 0;
                Navigator.pop(c);
              },
              child: const Text('Filtreleri temizle'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Uygula'),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget card(Fields r) {
    final cat = p.catalogOf(r);
    final part = r['part'] as Fields?;
    final serials = (part?['serials'] ?? r['serials'] ?? []) as List;
    return Card(
      child: ExpansionTile(
        key: ValueKey((r['kind'], r['id'])),
        trailing: p.editable && r['catalogId'] != null
            ? PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'Kaydı Sil') {
                    remove(r);
                  } else {
                    edit(r['kind'], r);
                  }
                },
                itemBuilder: (_) => [
                  for (final action in [
                    'Miktarı Düzenle',
                    'Açıklamayı Düzenle',
                    'Kaydı Sil',
                  ])
                    PopupMenuItem(value: action, child: Text(action)),
                ],
              )
            : null,
        title: Text(
          "${r['name']} · ${r['quantity'].toString().replaceAll('.', ',')} ${r['unit']}",
        ),
        subtitle: Text(
          "${cat['code']} · ${cat['category']}\n${part == null ? '' : 'Parça değişimi · '}Kaydedildi · ${r['created']}",
        ),
        childrenPadding: const EdgeInsets.all(12),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (r['description'] != null) Text(r['description']),
          if (r['kind'] == 'NEED') Text("${r['priority']} · ${r['reason']}"),
          if (part != null) ...[
            Text(
              "Eski parça · ${part['oldName']} ${part['oldBrand'] ?? ''} ${part['oldModel'] ?? ''}\n${part['unreadable'] == true ? 'Seri numarası okunamadı' : part['oldSerial'] ?? ''}\n${part['condition']} · ${part['disposition']} ${part['other'] ?? ''}",
            ),
            const Divider(),
            Text(
              "Yeni parça · ${cat['name']} ${cat['brand'] ?? ''} ${cat['model'] ?? ''}\nDeğişim nedeni · ${part['reason']}",
            ),
            for (final key in ['oldPhoto', 'newPhoto'])
              if (part[key] != null) ...[
                Text(
                  key == 'oldPhoto'
                      ? 'Eski Parça Fotoğrafı'
                      : 'Yeni Parça Fotoğrafı',
                ),
                if (p.entries('photos').any((f) => f['id'] == part[key]))
                  SizedBox(
                    height: 160,
                    child: FileImageView(
                      widget.photos,
                      part[key],
                      key: ValueKey((key, part[key])),
                    ),
                  )
                else
                  const Text('Fotoğraf artık erişilebilir değil.'),
              ],
          ],
          if (serials.isNotEmpty) Text("Seri · ${serials.join(', ')}"),
          if (p.editable && r['catalogId'] != null)
            Wrap(
              children: [
                TextButton(
                  onPressed: () => edit(r['kind'], r),
                  child: const Text('Düzenle'),
                ),
                TextButton(
                  onPressed: () => remove(r),
                  child: const Text('Kaydı Sil'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: p,
    builder: (context, _) {
      final t = widget.detail.item.task;
      final add = p.editable && p.used != false;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) leave();
        },
        child: AppShell(
          tab: AppTab.tasks,
          onSelected: leave,
          pages: const [],
          appBar: ElevoraAppBar(
            title: 'Malzeme ve Parçalar',
            unread: widget.detail.unread,
            onBack: leave,
            onNotifications: () => leave('notifications'),
          ),
          detail: Column(
            children: [
              if (p.busy) const LinearProgressIndicator(),
              if (p.error != null)
                Column(
                  children: [
                    Text(p.error!),
                    Wrap(
                      children: [
                        TextButton(
                          onPressed: () => p.load(),
                          child: const Text('Tekrar Dene'),
                        ),
                        if (p.pending != null)
                          TextButton(
                            onPressed: () {
                              p.pending = null;
                              p.load();
                            },
                            child: const Text('Değişikliği bırak ve yenile'),
                          ),
                      ],
                    ),
                  ],
                ),
              Expanded(
                child: AbsorbPointer(
                  absorbing: p.busy || p.pending != null,
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      TaskOperationCard('${taskTypes[t.type]} · ${t.number}', [
                        Text(t.title),
                        if (t.customerId != null)
                          Text('Müşteri ${t.customerId}'),
                        if (t.elevatorId != null)
                          Text('Asansör ${t.elevatorId}'),
                        Text(widget.detail.technician ?? ''),
                        Text(taskStatusLabels[t.status] ?? t.status),
                        const Text(
                          'Eklenen malzeme ve parçalar bu görevle ilişkilendirilecektir.',
                        ),
                      ]),
                      if (p.data != null) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final e in {
                              'Malzeme Çeşidi': '${p.types}',
                              'Kullanılan Miktar': p.totals.isEmpty
                                  ? '—'
                                  : p.totals,
                              'Parça Değişimi': '${p.replacements}',
                            }.entries)
                              Expanded(
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Text(
                                      '${e.value}\n${e.key}',
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        TaskOperationCard('Yeni Kayıt Ekle', [
                          Wrap(
                            children: [
                              TextButton.icon(
                                onPressed: add ? () => edit('USE') : null,
                                icon: const Icon(Icons.add_box_outlined),
                                label: const Text('Malzeme Ekle'),
                              ),
                              TextButton.icon(
                                onPressed: add ? () => edit('PART') : null,
                                icon: const Icon(Icons.swap_horiz),
                                label: const Text('Parça Değişimi'),
                              ),
                            ],
                          ),
                        ]),
                        const Text('Bu görevde malzeme kullanıldı mı?'),
                        Wrap(
                          children: [
                            for (final v in [true, false])
                              ChoiceChip(
                                label: Text(
                                  v
                                      ? 'Evet, malzeme kullanıldı'
                                      : 'Hayır, malzeme kullanılmadı',
                                ),
                                selected: p.used == v,
                                onSelected: p.editable
                                    ? (_) {
                                        if (!v && p.usage.isNotEmpty) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Mevcut kayıtlar varken Hayır seçilemez.',
                                              ),
                                            ),
                                          );
                                          return;
                                        }
                                        p.load({'kind': 'STATUS', 'used': v});
                                      }
                                    : null,
                              ),
                          ],
                        ),
                        if (p.used == false)
                          const Text('Bu görevde malzeme kullanılmadı.'),
                        Wrap(
                          children: [
                            for (final e in {
                              '': 'Tümü (${p.usage.length})',
                              'USE':
                                  'Malzemeler (${p.usage.length - p.replacements})',
                              'PART': 'Parça Değişimi (${p.replacements})',
                            }.entries)
                              ChoiceChip(
                                label: Text(e.value),
                                selected: p.kind == e.key,
                                onSelected: (_) =>
                                    setState(() => p.kind = e.key),
                              ),
                          ],
                        ),
                        TextField(
                          controller: search,
                          onChanged: (v) => setState(() => p.query = v),
                          decoration: InputDecoration(
                            hintText: 'Malzeme adı veya kodu ara...',
                            suffixIcon: IconButton(
                              onPressed: filters,
                              icon: const Icon(Icons.tune),
                            ),
                          ),
                        ),
                        if (p.visible.isEmpty)
                          Text(
                            p.query.isNotEmpty ||
                                    p.category.isNotEmpty ||
                                    p.day != null
                                ? 'Aramanıza uygun malzeme bulunamadı.'
                                : p.kind == 'PART'
                                ? 'Henüz parça değişimi kaydedilmedi.'
                                : 'Henüz malzeme eklenmedi.',
                          ),
                        for (final r in p.visible) card(r),
                        Card(
                          child: ExpansionTile(
                            title: Text(
                              'Ek Malzeme İhtiyacı (${p.needs.length})',
                            ),
                            children: [
                              for (final r in p.needs) card(r),
                              if (p.editable) ...[
                                const Text(
                                  'Görevin devamı için ek malzeme gerekiyor mu?',
                                ),
                                Wrap(
                                  children: [
                                    for (final v in [true, false])
                                      ChoiceChip(
                                        label: Text(v ? 'Evet' : 'Hayır'),
                                        selected: wantsNeed == v,
                                        onSelected: (_) =>
                                            setState(() => wantsNeed = v),
                                      ),
                                  ],
                                ),
                                if (wantsNeed == true)
                                  TextButton(
                                    onPressed: () => edit('NEED'),
                                    child: const Text('İhtiyaç Ekle'),
                                  ),
                              ],
                            ],
                          ),
                        ),
                        const TaskOperationCard('Göreve Ait Malzeme Kayıtları', [
                          Text(
                            'Eklediğiniz malzeme ve parça değişim kayıtları ilgili görevle ilişkilendirilir ve servis raporuna dahil edilir. Yalnızca görev sırasında gerçekten kullanılan malzemeleri ve değiştirilen parçaları kaydediniz.',
                          ),
                        ]),
                        if (p.data!['saved'] != null)
                          Text("Son kayıt · ${p.data!['saved']}"),
                      ],
                    ],
                  ),
                ),
              ),
              if (p.data != null) ...[
                Text(
                  p.busy
                      ? 'Kaydediliyor...'
                      : p.pending == null
                      ? 'Tüm değişiklikler kaydedildi.'
                      : 'Kaydedilmemiş değişiklikler var.',
                ),
                Text('${p.types} çeşit · ${p.replacements} parça değişimi'),
                FilledButton(
                  onPressed: p.busy
                      ? null
                      : () async {
                          if (p.pending == null || await p.load()) {
                            if (mounted) leave();
                          }
                        },
                  child: const Text('Kaydet ve Göreve Dön'),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
