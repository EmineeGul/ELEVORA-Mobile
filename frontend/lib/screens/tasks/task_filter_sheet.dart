import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/task_list.dart';
import '../../widgets/dashboard_task_cards.dart';

class TaskFilterSheet extends StatefulWidget {
  const TaskFilterSheet({
    super.key,
    required this.filters,
    required this.customers,
    required this.companyDate,
  });

  final TaskFilters filters;
  final Future<List<int>> Function(String) customers;
  final DateTime? companyDate;

  @override
  State<TaskFilterSheet> createState() => _TaskFilterSheetState();
}

class _TaskFilterSheetState extends State<TaskFilterSheet> {
  late TaskFilters _draft = widget.filters;
  bool _clearSearch = false;

  void _change(String key, String? value) =>
      setState(() => _draft = _draft.change(key, value));

  Widget _selector(
    String key,
    String title,
    Map<String, String> options, {
    String allLabel = 'Tümü',
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<String>(
      key: ValueKey((key, _draft.values[key])),
      initialValue: _draft.values[key] ?? '',
      isExpanded: true,
      decoration: InputDecoration(labelText: title),
      items: [
        DropdownMenuItem(value: '', child: Text(allLabel)),
        for (final option in options.entries)
          DropdownMenuItem(value: option.key, child: Text(option.value)),
      ],
      onChanged: (value) => _change(key, value),
    ),
  );

  Future<void> _dateRange() async {
    final from = DateTime.tryParse(_draft.values['dateFrom'] ?? '');
    final to = DateTime.tryParse(_draft.values['dateTo'] ?? '');
    final selected = await showDialog<DateTimeRange>(
      context: context,
      builder: (_) => _DateRangeDialog(
        from: from ?? widget.companyDate,
        to: to ?? widget.companyDate,
      ),
    );
    if (!mounted || selected == null) return;
    setState(
      () => _draft = _draft
          .change('dateFrom', taskDateParameter(selected.start))
          .change('dateTo', taskDateParameter(selected.end)),
    );
  }

  Future<void> _customer() async {
    final id = await showDialog<String>(
      context: context,
      builder: (_) => _CustomerPicker(widget.customers),
    );
    if (mounted && id != null) _change('customerId', id);
  }

  @override
  Widget build(BuildContext context) {
    final values = _draft.values;
    final custom = values['range'] == 'custom';
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Görevleri Filtrele',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _selector('type', 'Görev Türü', {
              ...taskTypes,
              'bakim': 'Periyodik Bakım',
              'ariza': 'Arıza Müdahalesi',
              'kontrol': 'Servis Kontrolü',
            }),
            _selector('status', 'Görev Durumu', {
              for (final entry in taskStatuses.entries)
                if (entry.key != 'dashboardPending' ||
                    values['status'] == entry.key)
                  entry.key: entry.value,
            }),
            _selector('priority', 'Öncelik', taskPriorities),
            _selector(
              'range',
              'Tarih Aralığı',
              {
                ...taskDateRanges,
                if (values['range'] == 'dashboardSummary')
                  'dashboardSummary': 'Ana sayfa • Günlük özet',
              },
              allLabel: 'Tüm Tarihler',
            ),
            if (custom)
              OutlinedButton.icon(
                onPressed: _dateRange,
                icon: const Icon(Icons.date_range_outlined),
                label: Text(
                  values['dateFrom'] == null
                      ? 'Başlangıç ve bitiş tarihi seç'
                      : "${values['dateFrom']} – ${values['dateTo']}",
                ),
              ),
            OutlinedButton.icon(
              onPressed: _customer,
              icon: const Icon(Icons.search),
              label: Text(
                values['customerId'] == null
                    ? 'Müşteri seç'
                    : "Müşteri #${values['customerId']}",
              ),
            ),
            if (values['urgent'] != null)
              CheckboxListTile(
                value: true,
                title: const Text('Aktif yüksek ve kritik görevler'),
                onChanged: (_) => _change('urgent', null),
              ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.navy),
              onPressed: custom && values['dateFrom'] == null
                  ? null
                  : () => Navigator.pop(context, (_draft, _clearSearch)),
              child: const Text('Filtreleri Uygula'),
            ),
            OutlinedButton(
              onPressed: () => setState(() {
                _draft = const TaskFilters();
                _clearSearch = true;
              }),
              child: const Text('Filtreleri Temizle'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateRangeDialog extends StatefulWidget {
  const _DateRangeDialog({this.from, this.to});
  final DateTime? from;
  final DateTime? to;

  @override
  State<_DateRangeDialog> createState() => _DateRangeDialogState();
}

class _DateRangeDialogState extends State<_DateRangeDialog> {
  final _form = GlobalKey<FormState>();
  late String _from = _format(widget.from);
  late String _to = _format(widget.to);

  static String _format(DateTime? date) =>
      date == null ? '' : taskDateParameter(date).split('-').reversed.join('.');

  DateTime? _parse(String input) {
    final value = input.trim();
    if (!RegExp(r'^\d{2}\.\d{2}\.\d{4}$').hasMatch(value)) return null;
    final date = DateTime.tryParse(value.split('.').reversed.join('-'));
    return _format(date) == value && date!.year > 0 ? date : null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Özel Tarih Aralığı'),
    scrollable: true,
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: _from,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Başlangıç tarihi',
              hintText: 'GG.AA.YYYY',
            ),
            onChanged: (value) => _from = value,
            validator: (value) =>
                _parse(_from) == null ? 'Geçerli bir tarih girin.' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: _to,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Bitiş tarihi',
              hintText: 'GG.AA.YYYY',
            ),
            onChanged: (value) => _to = value,
            validator: (value) {
              final date = _parse(_to);
              final from = _parse(_from);
              if (date == null) return 'Geçerli bir tarih girin.';
              if (from != null && date.isBefore(from)) {
                return 'Bitiş tarihi başlangıçtan önce olamaz.';
              }
              return null;
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Vazgeç'),
      ),
      FilledButton(
        onPressed: () {
          if (_form.currentState!.validate()) {
            Navigator.pop(
              context,
              DateTimeRange(start: _parse(_from)!, end: _parse(_to)!),
            );
          }
        },
        child: const Text('Tarihleri Seç'),
      ),
    ],
  );
}

class _CustomerPicker extends StatefulWidget {
  const _CustomerPicker(this.load);
  final Future<List<int>> Function(String) load;

  @override
  State<_CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends State<_CustomerPicker> {
  late Future<List<int>> _results = widget.load('');
  Timer? _debounce;
  String _search = '';

  void _load() => setState(() => _results = widget.load(_search));

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Müşteri seç'),
    content: SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Müşteri numarası'),
            onChanged: (value) {
              _search = value;
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 350), _load);
            },
          ),
          Flexible(
            child: FutureBuilder<List<int>>(
              future: _results,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(),
                  );
                }
                if (snapshot.hasError) {
                  return TextButton(
                    onPressed: _load,
                    child: const Text('Tekrar Dene'),
                  );
                }
                final ids = snapshot.data!;
                if (ids.isEmpty) return const Text('Müşteri bulunamadı.');
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: ids.length,
                  itemBuilder: (context, index) => ListTile(
                    title: Text('Müşteri #${ids[index]}'),
                    onTap: () => Navigator.pop(context, '${ids[index]}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, ''),
        child: const Text('Tümü'),
      ),
    ],
  );
}
