import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/performance.dart';
import '../../providers/performance_provider.dart';
import '../../repositories/performance_repository.dart';
import '../../widgets/dashboard_cards.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen(this.repository, {super.key, this.today});
  final PerformanceRepository repository;
  final DateTime? today;

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  late final PerformanceProvider stats;

  @override
  void initState() {
    super.initState();
    stats = PerformanceProvider(widget.repository)
      ..addListener(_changed)
      ..load(anchor: widget.today);
  }

  void _changed() {
    if (stats.expired) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    stats.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final date = await showDatePicker(
      context: context,
      initialDate: stats.date,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
      helpText: 'Dönem için tarih seçin',
    );
    if (mounted && date != null) await stats.load(anchor: date);
  }

  String get _range {
    final d = stats.date;
    final tr = MaterialLocalizations.of(context);
    if (stats.period == 'month') return tr.formatMonthYear(d);
    if (stats.period == 'day') return tr.formatFullDate(d);
    final monday = DateTime(d.year, d.month, d.day - d.weekday + 1);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    return '${tr.formatCompactDate(monday)} – ${tr.formatCompactDate(sunday)}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Performansım')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: RefreshIndicator(
            onRefresh: () => stats.load(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
                  for (final entry in const {'day':'Günlük','week':'Haftalık','month':'Aylık'}.entries)
                    ChoiceChip(
                      showCheckmark: false,
                      selectedColor: AppColors.navy,
                      labelStyle: TextStyle(color: stats.period == entry.key ? AppColors.white : AppColors.navy),
                      label: Text(entry.value),
                      selected: stats.period == entry.key,
                      onSelected: (selected) {
                        if (selected) stats.load(selected: entry.key);
                      },
                    ),
                ]),
                TextButton.icon(onPressed: _pick, icon: const Icon(Icons.date_range), label: Text(_range)),
                if (stats.data case final data?)
                  ..._results(data)
                else if (stats.error case final message?)
                  DashboardCard(child: Column(children: [
                    Text(message),
                    FilledButton(onPressed: () => stats.load(), child: const Text('Yeniden dene')),
                  ]))
                else
                  const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _grid(List<Widget> cards) => LayoutBuilder(builder: (context, box) {
    final columns = (box.maxWidth / MediaQuery.textScalerOf(context).scale(148)).floor().clamp(1, cards.length);
    final width = (box.maxWidth - (columns - 1) * 10) / columns;
    return Wrap(spacing: 10, runSpacing: 10, children: [
      for (final card in cards) SizedBox(width: width, child: card),
    ]);
  });

  Widget _metric(String title, Object value, String note, [Color color = AppColors.navy]) =>
      DashboardCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 23)),
        Text(note, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      ]));

  Widget _rate(String title, Rate rate, Color color) => _metric(title,
      rate.percent == null ? '—' : '%${_decimal(rate.percent!)}',
      rate.denominator == 0 ? 'Ölçülemedi' : '${rate.numerator} / ${rate.denominator}', color);

  String _decimal(double n) => n.toStringAsFixed(1).replaceFirst('.', ',');
  String _time(double? ms) => ms == null ? 'Ölçülemedi'
      : ms < 60000 ? '${_decimal(ms / 1000)} sn' : '${_decimal(ms / 60000)} dk';

  List<Widget> _results(PersonalPerformance d) => [
    Text('Saat dilimi · ${d.zone}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
    if (d.empty)
      const DashboardCard(child: Text('Seçilen dönemde performans kaydı yok.'))
    else ...[
      _heading('Dönem özeti'),
      _grid([
        _metric('Toplam', d.total, 'Dönemde oluşturulan'),
        _metric('Tamamlanan', d.completed, 'Bitiş tarihine göre', AppColors.teal),
        _metric('Kapatılan', d.closed, 'Bitiş tarihine göre'),
      ]),
      _heading('Performans oranları'),
      _grid([
        _rate('Tamamlama', d.completion, AppColors.teal),
        _rate('Yönetici onayı', d.approval, AppColors.info),
        _rate('Revizyon', d.revision, AppColors.warning),
      ]),
      _heading('Görev dağılımı'),
      DashboardCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Dönemde oluşturulan görevlerin güncel durumu'),
        if (d.completion.denominator == 0)
          const Text('Bu dönemde görev oluşturulmadı.')
        else ...[
          _bar('Tamamlanan', d.completion.numerator, d.completion.denominator, AppColors.teal),
          _bar('Diğer', d.completion.denominator - d.completion.numerator, d.completion.denominator, AppColors.navy),
        ],
      ])),
      _heading('Tamamlanma eğilimi'),
      _trend(d.series),
      _heading('Ortalama çalışma süresi'),
      _grid([
        _metric('Bakım', _time(d.maintenance.ms), '${d.maintenance.samples} ölçüm'),
        _metric('Müdahale', _time(d.intervention.ms), '${d.intervention.samples} arıza ölçümü'),
      ]),
      if (d.maintenance.ms != null || d.intervention.ms != null)
        _durations(d),
    ],
    _heading('Güncel iş yükü'),
    _grid([
      _metric('Bekleyen', d.pending, 'Tüm açık görevler'),
      _metric('Geciken', d.overdue, 'Açık görevler içinde', AppColors.error),
    ]),
  ];

  Widget _bar(String label, num value, num max, Color color, {String? display}) =>
      Padding(padding: const EdgeInsets.only(top: 12), child: Column(children: [
        Row(children: [Expanded(child: Text(label)), Flexible(child: Text(display ?? '$value'))]),
        const SizedBox(height: 5),
        LinearProgressIndicator(value: max == 0 ? 0 : value / max, color: color,
            minHeight: 10, borderRadius: BorderRadius.circular(6), backgroundColor: AppColors.border),
      ]));

  Widget _durations(PersonalPerformance d) {
    final max = [d.maintenance.ms, d.intervention.ms].whereType<double>().reduce((a,b) => a > b ? a : b);
    return Padding(padding: const EdgeInsets.only(top: 10), child: DashboardCard(child: Column(children: [
      if (d.maintenance.ms case final ms?) _bar('Bakım', ms, max, AppColors.teal, display: _time(ms)),
      if (d.intervention.ms case final ms?) _bar('Müdahale', ms, max, AppColors.info, display: _time(ms)),
    ])));
  }

  Widget _trend(List<CompletionPoint> points) {
    final peak = points.fold<int>(0, (a,p) => (p.count ?? 0) > a ? p.count! : a);
    final hourly = stats.period == 'day';
    return DashboardCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(hourly ? 'Saat başına görev' : 'Gün başına görev'),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, box) {
        final width = (box.maxWidth / (points.isEmpty ? 1 : points.length))
            .clamp(MediaQuery.textScalerOf(context).scale(48), double.infinity).toDouble();
        return SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
          for (final point in points)
            SizedBox(width: width, child: Column(children: [
              Text(point.count?.toString() ?? '—'),
              SizedBox(height: 96, child: Align(alignment: Alignment.bottomCenter,
                child: Container(width: 16, height: peak == 0 ? 0 : 90 * (point.count ?? 0) / peak,
                  decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(5))))),
              const Divider(height: 8),
              Text(hourly ? point.start.substring(11,16) : '${point.start.substring(8,10)}.${point.start.substring(5,7)}',
                  style: const TextStyle(fontSize: 12)),
            ])),
        ]));
      }),
      if (points.any((p) => p.count == null)) const Text('— Gelecek zaman dilimi'),
    ]));
  }
}
