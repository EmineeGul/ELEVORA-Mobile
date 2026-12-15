import 'package:flutter/material.dart';
import '../providers/material_management_provider.dart';
import '../repositories/attachment_repository.dart';
import 'attachment_preview.dart';
import 'entry_exit_guard.dart';

class MaterialEntryForm extends StatefulWidget {
  const MaterialEntryForm(
    this.provider,
    this.catalog,
    this.kind,
    this.row,
    this.photos, {
    super.key,
  });
  final MaterialManagementProvider provider;
  final Fields catalog;
  final String kind;
  final Fields? row;
  final AttachmentRepository photos;
  @override
  State<MaterialEntryForm> createState() => _MaterialEntryFormState();
}

class _MaterialEntryFormState extends State<MaterialEntryForm> {
  final key = GlobalKey<FormState>();
  late final Fields values = {
    ...?widget.row,
    ...?widget.row?['part'] as Fields?,
  };
  late final amount = TextEditingController(
    text: values['quantity']?.toString().replaceAll('.', ',') ?? '1',
  );
  bool get part => widget.kind == 'PART';
  bool get need => widget.kind == 'NEED';
  bool get divisible => widget.catalog['divisible'] == true;
  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  String? requiredText(String? v) =>
      v == null || v.trim().isEmpty ? 'Bu alan zorunludur.' : null;
  Widget field(
    String name,
    String label, {
    bool required = false,
    int lines = 1,
  }) => TextFormField(
    key: ValueKey(name),
    initialValue: values[name]?.toString(),
    decoration: InputDecoration(labelText: label),
    maxLines: lines,
    validator: required ? requiredText : null,
    onChanged: (v) => values[name] = v,
  );
  Widget select(String name, String label, List<String> options) =>
      DropdownButtonFormField<String>(
        initialValue: values[name],
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final s in options) DropdownMenuItem(value: s, child: Text(s)),
        ],
        validator: requiredText,
        onChanged: (v) => setState(() => values[name] = v),
      );
  Widget photo(String name, String label) {
    final photos = widget.provider.entries('photos');
    final selected = photos.where((e) => e['id'] == values[name]).firstOrNull;
    return Column(
      children: [
        DropdownButtonFormField<String>(
          initialValue: selected?['id'] ?? '',
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            const DropdownMenuItem(value: '', child: Text('Fotoğraf yok')),
            for (final f in photos)
              DropdownMenuItem(
                value: f['id'],
                child: Text(f['name'], overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => setState(() => values[name] = v == '' ? null : v),
        ),
        if (selected != null)
          SizedBox(
            height: 140,
            child: FileImageView(
              widget.photos,
              selected['id'],
              key: ValueKey(selected['id']),
            ),
          ),
      ],
    );
  }

  void adjust(int step) {
    final value = (thousandths(amount.text, divisible) ?? 0) + step * 1000;
    if (value > 0 && value <= 999999999999) amount.text = quantityText(value);
  }

  void submit() {
    if (!key.currentState!.validate()) return;
    if (part) {
      for (final field in ['oldPhoto', 'newPhoto']) {
        if (!widget.provider
            .entries('photos')
            .any((f) => f['id'] == values[field])) {
          values[field] = null;
        }
      }
    }
    final c = widget.catalog;
    final command = <String, dynamic>{
      'kind': widget.kind,
      'id': widget.row?['id'],
      'catalogId': c['id'],
      'unit': c['unit'],
      'quantity': amount.text.trim().replaceAll(',', '.'),
      for (final k in [
        'description',
        if (!need) 'itemId',
        if (need || part) 'reason',
        if (need) 'priority',
        if (!need) 'serials',
        if (part) ...[
          'oldName',
          'oldBrand',
          'oldModel',
          'oldSerial',
          'unreadable',
          'condition',
          'disposition',
          'other',
          'oldPhoto',
          'newPhoto',
        ],
      ])
        k: values[k],
    };
    Navigator.pop(context, command);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.catalog;
    return EntryExitGuard(
      save: submit,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          18,
          16,
          18,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Form(
          key: key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                part
                    ? 'Parça Değişimi ${widget.row == null ? 'Ekle' : 'Düzenle'}'
                    : need
                    ? 'Ek Malzeme İhtiyacı'
                    : 'Malzeme Bilgileri',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (part) ...[
                const Text('Eski parça'),
                field('oldName', 'Parça adı', required: true),
                field('oldBrand', 'Eski marka'),
                field('oldModel', 'Eski model'),
                if (values['unreadable'] != true)
                  field('oldSerial', 'Eski seri numarası'),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: values['unreadable'] == true,
                  onChanged: (v) => setState(() {
                    values['unreadable'] = v;
                    if (v == true) values['oldSerial'] = null;
                  }),
                  title: const Text('Seri numarası okunamadı'),
                ),
                select('condition', 'Fiziksel durum', [
                  'Arızalı',
                  'Aşınmış',
                  'Hasarlı',
                  'Kullanım ömrü dolmuş',
                  'Diğer',
                ]),
                select('disposition', 'Eski parçanın işlem durumu', [
                  'Depoya teslim edilecek',
                  'İncelemeye gönderilecek',
                  'İade edilecek',
                  'Yetkili değerlendirmesi bekleniyor',
                  'Diğer',
                ]),
                if (values['condition'] == 'Diğer' ||
                    values['disposition'] == 'Diğer')
                  field('other', 'Diğer açıklaması', required: true),
                photo('oldPhoto', 'Eski Parça Fotoğrafı'),
                const Divider(),
                const Text('Yeni parça'),
              ],
              Text(
                "${c['name']} · ${c['code']}\n${c['category']} · ${c['unit']}\n${c['brand'] ?? ''} ${c['model'] ?? ''}",
              ),
              if (widget.row == null &&
                  widget.provider.usage.any((r) => r['catalogId'] == c['id']))
                const Text('Bu malzeme mevcut. Yeni kayıt ayrı tutulacak.'),
              Row(
                children: [
                  IconButton(
                    onPressed: () => adjust(-1),
                    icon: const Icon(Icons.remove),
                  ),
                  Expanded(
                    child: TextFormField(
                      controller: amount,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: divisible,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Miktar',
                        errorMaxLines: 3,
                      ),
                      validator: (v) => thousandths(v ?? '', divisible) == null
                          ? divisible
                                ? 'Pozitif, en çok üç ondalık basamaklı miktar girin.'
                                : 'Pozitif tam sayı girin.'
                          : null,
                    ),
                  ),
                  IconButton(
                    onPressed: () => adjust(1),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (!need && (part || c['tracked'] == true))
                TextFormField(
                  initialValue: (values['serials'] as List? ?? []).join('\n'),
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Yeni seri numaraları',
                    hintText: 'Her satıra bir seri numarası',
                    errorMaxLines: 2,
                  ),
                  validator: (v) {
                    final list = (v ?? '')
                        .split('\n')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();
                    if ((c['tracked'] == true || list.isNotEmpty) &&
                        list.length * 1000 !=
                            thousandths(amount.text, divisible)) {
                      return 'Her parça için bir seri numarası girin.';
                    }
                    if (list.map((s) => s.toUpperCase()).toSet().length !=
                        list.length) {
                      return 'Seri numarası tekrarlanamaz.';
                    }
                    values['serials'] = list;
                    return null;
                  },
                ),
              if (part) photo('newPhoto', 'Yeni Parça Fotoğrafı'),
              if (need || part)
                field(
                  'reason',
                  need ? 'İhtiyaç nedeni' : 'Parça değişim nedeni',
                  required: true,
                  lines: 2,
                ),
              if (need)
                select('priority', 'Öncelik', ['Normal', 'Yüksek', 'Acil']),
              if (!need)
                DropdownButtonFormField<int>(
                  initialValue: values['itemId'] ?? 0,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Kontrol maddesi',
                  ),
                  items: [
                    const DropdownMenuItem(value: 0, child: Text('İlişki yok')),
                    for (final i in widget.provider.entries('items'))
                      DropdownMenuItem(
                        value: i['id'],
                        child: Text(
                          i['title'],
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => values['itemId'] = v == 0 ? null : v,
                ),
              field('description', 'Açıklama', lines: 3),
              FilledButton(
                onPressed: submit,
                child: Text(
                  need
                      ? 'Malzeme İhtiyacını Kaydet'
                      : part
                      ? 'Değişimi Kaydet'
                      : widget.row == null
                      ? 'Malzemeyi Ekle'
                      : 'Kaydet',
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Vazgeç'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
