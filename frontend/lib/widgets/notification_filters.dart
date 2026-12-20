import 'package:flutter/material.dart';

const notificationCategories = {
  'tasks': 'Görevler',
  'urgent': 'Acil',
  'maintenance': 'Bakımlar',
  'approvals': 'Onaylar',
  'faults': 'Arızalar',
};

Future<Map<String, String>?> showNotificationFilters(
    BuildContext context, Map<String, String> filters) {
  final draft = {...filters};
  return showModalBottomSheet<Map<String, String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(builder: (context, update) {
      Widget choices(String key, String title, Map<String, String> options) =>
          DropdownButtonFormField<String>(
            decoration: InputDecoration(labelText: title),
            initialValue: draft[key] ?? '',
            items: [
              const DropdownMenuItem(value: '', child: Text('Tümü')),
              for (final entry in options.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: (value) => update(() {
              if (value == null || value.isEmpty) {
                draft.remove(key);
              } else {
                draft[key] = value;
              }
            }),
          );

      final start = DateTime.tryParse(draft['dateFrom'] ?? '');
      final end = DateTime.tryParse(draft['dateTo'] ?? '');
      final range = start == null || end == null ? null : DateTimeRange(start: start, end: end);
      final local = MaterialLocalizations.of(context);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Bildirim Filtreleri', style: Theme.of(context).textTheme.titleLarge),
          choices('category', 'Bildirim kategorisi', notificationCategories),
          choices('read', 'Okunma durumu', const {'false': 'Okunmamış', 'true': 'Okunmuş'}),
          choices('priority', 'Öncelik', const {
            'dusuk': 'Düşük', 'orta': 'Orta', 'yuksek': 'Yüksek', 'kritik': 'Kritik',
          }),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tarih aralığı'),
            subtitle: Text(range == null ? 'Tüm tarihler' :
                '${local.formatShortDate(range.start)} – ${local.formatShortDate(range.end)}'),
            trailing: range == null ? const Icon(Icons.date_range) : IconButton(
              tooltip: 'Tarihleri temizle',
              onPressed: () => update(() {
                draft.remove('dateFrom');
                draft.remove('dateTo');
              }),
              icon: const Icon(Icons.close),
            ),
            onTap: () async {
              final selected = await showDateRangePicker(
                context: context, firstDate: DateTime(1), lastDate: DateTime(9999, 12, 31),
                initialDateRange: range,
              );
              if (selected == null || !context.mounted) return;
              update(() {
                draft['dateFrom'] = selected.start.toIso8601String().substring(0, 10);
                draft['dateTo'] = selected.end.toIso8601String().substring(0, 10);
              });
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('İşlem gerektiren bildirimler'),
            value: draft['actionRequired'] == 'true',
            onChanged: (value) => update(() {
              if (value) {
                draft['actionRequired'] = 'true';
              } else {
                draft.remove('actionRequired');
              }
            }),
          ),
          Wrap(spacing: 12, children: [
            TextButton(onPressed: () => Navigator.pop(context, <String, String>{}),
              child: const Text('Filtreleri Temizle')),
            FilledButton(onPressed: () => Navigator.pop(context, draft),
              child: const Text('Uygula')),
          ]),
        ]),
      );
    }),
  );
}
