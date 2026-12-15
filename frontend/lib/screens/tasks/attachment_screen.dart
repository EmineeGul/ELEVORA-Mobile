import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/task_detail.dart';
import '../../providers/attachment_provider.dart';
import '../../repositories/attachment_repository.dart';
import '../../services/attachment_picker.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/attachment_preview.dart';
import '../../widgets/entry_exit_guard.dart';
import '../../widgets/dashboard_task_cards.dart';
import '../../widgets/task_operation_widgets.dart';

class AttachmentScreen extends StatefulWidget {
  const AttachmentScreen(
    this.detail,
    this.repo, {
    super.key,
    this.picker = const DeviceAttachmentPicker(),
  });
  final TaskDetail detail;
  final AttachmentRepository repo;
  final AttachmentPicker picker;
  @override
  State<AttachmentScreen> createState() => _AttachmentScreenState();
}

class _AttachmentScreenState extends State<AttachmentScreen> {
  late final p = AttachmentProvider(widget.repo)..run();
  final search = TextEditingController();
  bool get upkeep => widget.detail.item.task.type == 'bakim';
  Map<String, String> get labels => {
    ...categories(upkeep, false),
    ...documentCategories,
    if (!upkeep) ...{
      'ONCESI': 'Müdahale öncesi',
      'BAKIM': 'Müdahale sırasında',
      'SONRASI': 'Müdahale sonrası',
    },
    'ARIZA': upkeep ? 'Uygunsuzluk' : 'Arıza Tespiti',
  };
  @override
  void dispose() {
    search.dispose();
    p.dispose();
    super.dispose();
  }

  void message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> leave([Object? target]) async {
    if (p.busy) {
      message('İşlem devam ediyor. Lütfen bekleyin.');
      return;
    }
    if (p.pending.isNotEmpty) {
      final save = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Kaydedilmemiş Dosyalar'),
          content: const Text(
            'Eklediğiniz dosyalarda kaydedilmemiş değişiklikler bulunuyor. Ekrandan ayrılmadan önce değişikliklerinizi kaydetmek ister misiniz?',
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
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Kaydet ve Çık'),
            ),
          ],
        ),
      );
      if (save == null || save && !await p.retry()) return;
    }
    if (mounted) {
      Navigator.pop(context, (
        files: p.loaded ? p.files : null,
        target: target,
      ));
    }
  }

  Future<void> pick(int source) async {
    try {
      final selected = await widget.picker.pick(source);
      for (final file in selected) {
        if (!mounted) return;
        try {
          final upload = await readUpload(file, p.limit);
          if (mounted) await edit(upload: upload);
        } catch (e) {
          if (mounted) message(fileError(e));
        }
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      if (source != 0 || !e.code.contains('denied')) {
        message('Dosya seçilemedi. Cihaz erişimini kontrol edin.');
        return;
      }
      final denied = e.code.contains('without_prompt');
      final proceed = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Kamera Erişimi'),
          content: const Text(
            'Göreve ait fotoğrafları çekebilmek için kamera erişimine izin vermeniz gerekmektedir.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(denied ? 'Ayarlara Git' : 'İzin Ver'),
            ),
          ],
        ),
      );
      if (proceed == true && mounted) {
        if (denied) {
          final opened = await const MethodChannel(
            'elevora/attachment-settings',
          ).invokeMethod<bool>('open');
          if (opened != true && mounted) {
            message('Uygulama ayarlarından kamera iznini kontrol edin.');
          }
        } else {
          await pick(0);
        }
      }
    } catch (e) {
      if (mounted) {
        message(
          source == 0
              ? 'Kamera erişimi sağlanamadı. Cihaz ayarlarından kamera iznini kontrol edin.'
              : 'Dosya seçilemedi. Erişim iznini kontrol edin.',
        );
      }
    }
  }

  Future<void> edit({Fields? file, Upload? upload}) async {
    final pdf = file == null
        ? upload!.mime == 'application/pdf'
        : document(file);
    final kind = pdf ? 'Belge' : 'Fotoğraf';
    final options = categories(upkeep, pdf);
    String? category = options.containsKey(file?['category'])
        ? file!['category']
        : null;
    int? item = file?['itemId'];
    String description = file?['description'] ?? '';
    void submit(BuildContext c) => Navigator.pop(c, {
      'category': category,
      'description': description,
      'itemId': item,
    });
    final fields = await showModalBottomSheet<Fields>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => EntryExitGuard(
          files: true,
          save: category == null ? null : () => submit(c),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              18,
              16,
              18,
              MediaQuery.viewInsetsOf(c).bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$kind Bilgileri',
                  style: Theme.of(c).textTheme.titleLarge,
                ),
                if (!pdf)
                  SizedBox(
                    height: 155,
                    child: upload != null
                        ? Image.memory(
                            upload.bytes,
                            errorBuilder: (_, _, _) =>
                                const Text('Önizleme alınamadı'),
                          )
                        : FileImageView(widget.repo, file!['id']),
                  ),
                Text(
                  "${file?['name'] ?? upload!.name} · ${file?['size'] ?? upload!.bytes.length} bayt",
                ),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Kategori *'),
                  items: [
                    for (final e in options.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) => update(() => category = v),
                ),
                TextFormField(
                  initialValue: description,
                  maxLines: 3,
                  onChanged: (v) => description = v,
                  decoration: InputDecoration(
                    labelText: 'Açıklama',
                    hintText: pdf
                        ? 'Belge açıklaması'
                        : 'Fotoğrafın neyi gösterdiğini açıklayınız...',
                  ),
                ),
                DropdownButtonFormField<int>(
                  initialValue: item ?? 0,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kontrol maddesi',
                  ),
                  items: [
                    const DropdownMenuItem(value: 0, child: Text('İlişki yok')),
                    for (final i in p.items)
                      DropdownMenuItem(
                        value: i['id'],
                        child: Text(
                          i['title'],
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => item = v == 0 ? null : v,
                ),
                const Text('Orijinal dosya konum bilgisi içerebilir.'),
                FilledButton(
                  onPressed: category == null ? null : () => submit(c),
                  child: Text(pdf ? 'Belgeyi Kaydet' : 'Fotoğrafı Kaydet'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(c),
                  child: const Text('Vazgeç'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (fields == null || !mounted) return;
    if (upload != null) {
      final pending = (upload: upload, fields: fields);
      p.pending.add(pending);
      p.selectedAt[upload.key] = DateTime.now();
      await p.run(() => p.send(pending));
    } else {
      await p.run(() => widget.repo.save(fields, id: file!['id']));
    }
    if (mounted && p.error != null) message(p.error!);
  }

  Future<void> remove(Fields f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Dosyayı Sil'),
        content: Text(
          'Bu dosyayı görev kayıtlarından kaldırmak istediğinizden emin misiniz?${f['itemId'] == null ? '' : ' Kontrol maddesinin kanıtı eksilebilir.'}',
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
    if (ok == true &&
        mounted &&
        !await p.run(() => widget.repo.remove(f['id'])) &&
        mounted) {
      message(p.error!);
    }
  }

  void view(Fields f) {
    final list = document(f)
        ? [f]
        : p.visible.where((v) => !document(v)).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AttachmentViewer(widget.repo, list, list.indexOf(f), labels),
      ),
    );
  }

  Future<void> filters() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => StatefulBuilder(
        builder: (c, change) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              DropdownButtonFormField(
                initialValue: p.category,
                items: [
                  for (final e in {'': 'Tüm kategoriler', ...labels}.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) => p.category = v!,
              ),
              DropdownButtonFormField(
                initialValue: p.status,
                items: [
                  for (final v in [
                    '',
                    'Kaydedildi',
                    'Yükleniyor',
                    'Yükleme Bekliyor',
                    'Yükleme Başarısız',
                  ])
                    DropdownMenuItem(
                      value: v,
                      child: Text(v.isEmpty ? 'Tüm durumlar' : v),
                    ),
                ],
                onChanged: (v) => p.status = v!,
              ),
              DropdownButtonFormField(
                initialValue: p.sort,
                items: [
                  for (final e in ['En yeni', 'En eski', 'Dosya adı'].indexed)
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
                  if (c.mounted) change(() => p.date = d);
                },
                child: Text(
                  p.date?.toString().substring(0, 10) ?? 'Eklenme tarihi',
                ),
              ),
              TextButton(
                onPressed: () {
                  p.clear();
                  search.clear();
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
      ),
    );
    if (mounted) setState(() {});
  }

  Widget card(Fields f) {
    final pdf = document(f);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => view(f),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!pdf)
              Expanded(
                child: FileImageView(
                  widget.repo,
                  f['id'],
                  key: ValueKey(f['id']),
                ),
              ),
            Row(
              children: [
                if (pdf) const Icon(Icons.picture_as_pdf),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Text(
                      labels[f['category']] ?? 'Fotoğraf',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'Görüntüle') {
                      view(f);
                    } else if (v == 'Sil') {
                      remove(f);
                    } else {
                      edit(file: f);
                    }
                  },
                  itemBuilder: (_) => [
                    for (final v in [
                      'Görüntüle',
                      if (p.editable) ...[
                        'Bilgileri Düzenle',
                        'Kategoriyi Değiştir',
                        'Sil',
                      ],
                    ])
                      PopupMenuItem(value: v, child: Text(v)),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                "${pdf || '${f['description'] ?? ''}'.isEmpty ? f['name'] : f['description']}\n${dateOf(f)}\n${f['size']} bayt · Kaydedildi",
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: p,
    builder: (context, _) {
      final t = widget.detail.item.task;
      final visible = p.status.isEmpty || p.status == 'Kaydedildi'
          ? p.visible
          : <Fields>[];
      final pending = p.pending.where(
        (job) => p.showPending(job.upload, job.fields),
      );
      final photos = visible.where((f) => !document(f)).toList(),
          docs = visible.where(document).toList();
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
            title: 'Fotoğraf ve Belgeler',
            unread: widget.detail.unread,
            onBack: leave,
            onNotifications: () => leave('notifications'),
          ),
          detail: Column(
            children: [
              if (p.busy) const LinearProgressIndicator(),
              if (p.error != null)
                ListTile(
                  title: Text(p.error!),
                  trailing: TextButton(
                    onPressed: p.pending.isEmpty ? () => p.run() : p.retry,
                    child: const Text('Tekrar Dene'),
                  ),
                ),
              Expanded(
                child: AbsorbPointer(
                  absorbing: p.busy,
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
                          'Eklenen fotoğraf ve belgeler bu görevle ilişkilendirilecektir.',
                        ),
                      ]),
                      if (p.loaded) ...[
                        Row(
                          children: [
                            for (final e in {
                              'Fotoğraf': p.photos,
                              'Belge': p.docs,
                              'Toplam Dosya': p.files.length,
                            }.entries)
                              Expanded(
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    child: Text(
                                      '${e.value}\n${e.key}',
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (p.editable)
                          TaskOperationCard('Yeni Dosya Ekle', [
                            Row(
                              children: [
                                for (final e in [
                                  'Fotoğraf Çek',
                                  'Galeriden Seç',
                                  'Belge Ekle',
                                ].indexed)
                                  Expanded(
                                    child: TextButton(
                                      onPressed: () => pick(e.$1),
                                      child: Column(
                                        children: [
                                          Icon(
                                            [
                                              Icons.camera_alt,
                                              Icons.collections,
                                              Icons.upload_file,
                                            ][e.$1],
                                          ),
                                          Text(
                                            e.$2,
                                            textAlign: TextAlign.center,
                                          ),
                                          Text(
                                            const [
                                              'Kamerayı aç',
                                              'Fotoğraf ekle',
                                              'PDF ve dosya',
                                            ][e.$1],
                                            textAlign: TextAlign.center,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ]),
                        Wrap(
                          children: [
                            for (final e in [
                              'Tümü (${p.files.length})',
                              'Fotoğraflar (${p.photos})',
                              'Belgeler (${p.docs})',
                            ].indexed)
                              ChoiceChip(
                                label: Text(e.$2),
                                selected: p.tab == e.$1,
                                onSelected: (_) => setState(() => p.tab = e.$1),
                              ),
                          ],
                        ),
                        TextField(
                          controller: search,
                          onChanged: (v) => setState(() => p.query = v),
                          decoration: InputDecoration(
                            hintText: 'Dosya veya açıklama ara...',
                            suffixIcon: IconButton(
                              onPressed: filters,
                              icon: const Icon(Icons.tune),
                            ),
                          ),
                        ),
                        if (p.status != 'Kaydedildi')
                          for (final job in pending)
                            ListTile(
                              title: Text(job.upload.name),
                              subtitle: Text(p.stateOf(job.upload)),
                              trailing: TextButton(
                                onPressed: () => p.run(() => p.send(job)),
                                child: const Text('Tekrar Dene'),
                              ),
                            ),
                        if (visible.isEmpty &&
                            pending.isEmpty &&
                            (p.query.isNotEmpty ||
                                p.category.isNotEmpty ||
                                p.date != null))
                          const Text('Aramanıza uygun dosya bulunamadı.'),
                        if (p.tab != 2) ...[
                          const Text('Görev Fotoğrafları'),
                          if (photos.isEmpty)
                            const Text(
                              'Henüz fotoğraf eklenmedi.\nGöreve ait fotoğrafları kamera veya galeriden ekleyebilirsiniz.',
                            ),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisExtent: 260,
                            children: [
                              for (final f in photos) card(f),
                              if (p.editable)
                                OutlinedButton(
                                  onPressed: () => showModalBottomSheet<void>(
                                    context: context,
                                    builder: (c) => Wrap(
                                      children: [
                                        for (final e in [
                                          'Fotoğraf Çek',
                                          'Galeriden Seç',
                                        ].indexed)
                                          ListTile(
                                            title: Text(e.$2),
                                            onTap: () {
                                              Navigator.pop(c);
                                              pick(e.$1);
                                            },
                                          ),
                                      ],
                                    ),
                                  ),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_a_photo_outlined),
                                      Text('Fotoğraf Ekle'),
                                      Text('Yeni görsel ekleyin'),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                        if (p.tab != 1) ...[
                          const Text('Görev Belgeleri'),
                          if (docs.isEmpty)
                            const Text(
                              'Henüz belge eklenmedi.\nGöreve ait teknik belgeleri buradan ekleyebilirsiniz.',
                            ),
                          for (final f in docs) card(f),
                          if (p.editable)
                            TextButton(
                              onPressed: () => pick(2),
                              child: const Text('Yeni Belge Ekle'),
                            ),
                        ],
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Text(
                              'Göreve Ait Dosyalar\nEklediğiniz fotoğraf ve belgeler ilgili görev kaydıyla ilişkilendirilir ve yetkili kişiler tarafından görüntülenebilir. Yalnızca görevle ilgili görselleri ve belgeleri ekleyiniz. Gereksiz kişisel bilgileri içeren dosyaları yüklemeyiniz. Orijinal dosya konum bilgisi içerebilir.',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (p.loaded) ...[
                Text(p.summary),
                FilledButton(
                  onPressed: p.busy
                      ? null
                      : () async {
                          if (await p.retry() && mounted) leave();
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
