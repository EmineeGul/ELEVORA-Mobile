import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/calendar_task.dart';
import '../../models/calendar_item.dart';
import '../../providers/calendar_provider.dart';
import '../../repositories/task_repository.dart';
import '../../widgets/dashboard_cards.dart';
import '../../widgets/dashboard_task_cards.dart';
import '../../widgets/task_presentation.dart';

enum _CalendarView {
  daily('Günlük', 'gün'),
  weekly('Haftalık', 'hafta'),
  monthly('Aylık', 'ay');

  const _CalendarView(this.label, this.unit);
  final String label;
  final String unit;
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.repository,
    required this.active,
    required this.onTask,
  });

  final ValueChanged<int> onTask;
  final TaskRepository repository;
  final bool active;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _months = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];
  static const _days = [
    'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar',
  ];
  static const _shortDays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  static const _heading = TextStyle(
    fontSize: 17,
    color: AppColors.navy,
    fontWeight: FontWeight.bold,
  );

  _CalendarView _view = _CalendarView.monthly;
  DateTime _selected = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);
  late CalendarProvider _calendar;

  @override
  void initState() {
    super.initState();
    _calendar = CalendarProvider(widget.repository);
    if (widget.active) _activate();
  }

  @override
  void didUpdateWidget(CalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed = !identical(widget.repository, oldWidget.repository);
    if (changed) {
      _calendar.dispose();
      _calendar = CalendarProvider(widget.repository);
    }
    if (widget.active && (changed || !oldWidget.active)) _activate();
  }

  void _activate() {
    _calendar.loadStats();
    _calendar.loadItems();
    _load();
  }

  @override
  void dispose() {
    _calendar.dispose();
    super.dispose();
  }

  (DateTime, int) get _visibleDays {
    if (_view == _CalendarView.daily) return (_selected, 1);
    final weekly = _view == _CalendarView.weekly;
    final anchor = weekly ? _selected : _month;
    final offset = anchor.weekday - DateTime.monday;
    final start = DateUtils.addDaysToDate(anchor, -offset);
    final days = DateUtils.getDaysInMonth(anchor.year, anchor.month);
    return (start, weekly ? 7 : ((offset + days + 6) ~/ 7) * 7);
  }

  void _load({bool retry = false}) {
    final (start, count) = _visibleDays;
    _calendar.load(start, DateUtils.addDaysToDate(start, count - 1), retry: retry);
  }

  String _monthLabel(DateTime date) => '${_months[date.month - 1]} ${date.year}';

  String _dateLabel(DateTime date) =>
      '${date.day} ${_monthLabel(date)}, ${_days[date.weekday - 1]}';

  void _select(DateTime date) {
    setState(() {
      _selected = DateUtils.dateOnly(date);
      _month = DateTime(date.year, date.month);
    });
    _load();
  }

  void _move(int delta) {
    if (_view == _CalendarView.monthly) {
      final month = DateUtils.addMonthsToMonthDate(_month, delta);
      final lastDay = DateUtils.getDaysInMonth(month.year, month.month);
      _select(DateTime(month.year, month.month, _selected.day.clamp(1, lastDay).toInt()));
      return;
    }
    final step = _view == _CalendarView.weekly ? 7 : 1;
    _select(DateUtils.addDaysToDate(_selected, delta * step));
  }

  String _periodLabel(DateTime start) {
    if (_view == _CalendarView.monthly) return _monthLabel(_month);
    if (_view == _CalendarView.daily) return _dateLabel(_selected);
    final end = DateUtils.addDaysToDate(start, 6);
    final first = StringBuffer(start.day);
    if (start.month != end.month) first.write(' ${_months[start.month - 1]}');
    if (start.year != end.year) first.write(' ${start.year}');
    return '$first – ${end.day} ${_monthLabel(end)}';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _calendar,
    builder: (context, _) => _content(),
  );

  Widget _content() {
    final (start, count) = _visibleDays;
    final weeks = count ~/ 7;
    final today = DateTime.now();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Takvim ve Bakım Planları',
                style: _heading.copyWith(fontSize: 22),
              ),
            ),
            const Icon(Icons.calendar_month_outlined, color: AppColors.teal),
          ],
        ),
        const SizedBox(height: 6),
        const Text('Görevlerinizi ve planlanan bakım ziyaretlerinizi takip edin.'),
        const SizedBox(height: 16),
        _statistics(),
        const SizedBox(height: 20),
        Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _viewSelector(),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Önceki ${_view.unit}',
                      onPressed: () => _move(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        _periodLabel(start),
                        style: _heading,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sonraki ${_view.unit}',
                      onPressed: () => _move(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                    OutlinedButton(
                      onPressed: () => _select(DateTime.now()),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: const Text('Bugün'),
                    ),
                    IconButton(
                      tooltip: 'Filtreler',
                      onPressed: _showFilters,
                      icon: Badge(
                        isLabelVisible: _calendar.filters.isNotEmpty,
                        backgroundColor: AppColors.teal,
                        child: const Icon(Icons.tune),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_calendar.loading)
                  const LinearProgressIndicator(
                    color: AppColors.teal,
                    semanticsLabel: 'Görevler yükleniyor',
                  )
                else if (_calendar.failed)
                  TextButton.icon(
                    onPressed: () => _load(retry: true),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Görevler alınamadı. Tekrar dene'),
                  ),
                if (_view != _CalendarView.daily)
                Table(
                  children: [
                    TableRow(
                      children: [
                        for (final day in _shortDays)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(day, textAlign: TextAlign.center),
                          ),
                      ],
                    ),
                    for (var week = 0; week < weeks; week++)
                      TableRow(
                        children: [
                          for (var column = 0; column < 7; column++)
                            _dayCell(
                              DateUtils.addDaysToDate(start, week * 7 + column),
                              today,
                            ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(_dateLabel(_selected), style: _heading),
        if (!_calendar.loading && !_calendar.failed) ..._timeline(),
        if (!_calendar.loading && !_calendar.failed) ..._planAlerts(),
        ..._currentSection(
          'Yaklaşan Bakım Planları',
          _calendar.upcoming,
          'Önümüzdeki 7 gün için planlanmış bakım yok.',
          maintenance: true,
        ),
        ..._currentSection(
          'Geciken ve Acil Görevler',
          _calendar.alerts,
          'Geciken veya acil göreviniz yok.',
          maintenance: false,
        ),
      ],
    );
  }

  List<Widget> _currentSection(
    String title,
    List<CalendarItem> items,
    String emptyMessage, {
    required bool maintenance,
  }) => [
    const SizedBox(height: 20),
    Text(title, style: _heading),
    const SizedBox(height: 10),
    if (_calendar.itemsLoading)
      const LinearProgressIndicator(color: AppColors.teal)
    else if (_calendar.itemsFailed)
      TextButton.icon(
        onPressed: _calendar.loadItems,
        icon: const Icon(Icons.refresh),
        label: const Text('Görevler alınamadı. Tekrar dene'),
      )
    else if (items.isEmpty)
      DashboardCard(child: Text(emptyMessage))
    else
      for (final item in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _currentCard(item, maintenance: maintenance),
        ),
  ];

  String _delay(int seconds) {
    final duration = Duration(seconds: seconds);
    if (duration.inDays > 0) return '${duration.inDays} gün ${duration.inHours % 24} sa gecikti';
    if (duration.inHours > 0) return '${duration.inHours} sa ${duration.inMinutes % 60} dk gecikti';
    if (duration.inMinutes > 0) return '${duration.inMinutes} dk gecikti';
    return '1 dk’dan az gecikti';
  }

  Widget _currentCard(CalendarItem item, {required bool maintenance, bool inSheet = false}) {
    final scheduled = item.scheduled;
    final delay = item.overdueSeconds;
    final type = item.type == 'servis' ? 'Servis' : taskTypes[item.type] ?? item.type;
    final references = [
      if (item.title != null) item.title!,
      if (item.customerName != null) item.customerName!,
      if (item.elevatorCode != null) item.elevatorCode!,
    ];
    return DashboardCard(
      outlined: true,
      urgent: !maintenance && (item.urgent || delay != null),
      onTap: () {
        if (inSheet) Navigator.of(context).pop();
        widget.onTask(item.id);
      },
      child: Row(
        children: [
          DashboardIcon(
            maintenance ? Icons.build_outlined : taskTypeIcon(item.type),
            maintenance || (!item.urgent && delay == null) ? AppColors.teal : AppColors.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$type • ${item.number}', style: _heading.copyWith(fontSize: 14)),
                if (references.isNotEmpty) Text(references.join(' • ')),
                if (scheduled != null)
                  Text(formatTaskDate(DateTime.parse(scheduled))),
                if (!maintenance) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (delay != null) DashboardTag(_delay(delay), AppColors.error),
                      if (item.urgent)
                        DashboardTag(
                          'Acil • ${taskPriorities[item.priority] ?? item.priority}',
                          AppColors.warning,
                        ),
                      DashboardTag(
                        taskStatusLabels[item.status] ?? item.status,
                        taskStatusColor(item.status),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right, semanticLabel: 'Görev detayı'),
        ],
      ),
    );
  }

  Widget _statistics() {
    final stats = _calendar.stats;
    return Column(
      children: [
        Row(
          children: [
            _stat(CalendarGroup.today, 'Bugünkü Görevler', stats?.today, Icons.assignment_outlined, AppColors.navy),
            const SizedBox(width: 10),
            _stat(CalendarGroup.week, 'Bu Haftaki Görevler', stats?.thisWeek, Icons.date_range_outlined, AppColors.teal),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _stat(CalendarGroup.maintenance, 'Yaklaşan Bakımlar', stats?.upcomingMaintenance, Icons.build_outlined, AppColors.info),
            const SizedBox(width: 10),
            _stat(CalendarGroup.overdue, 'Geciken Görevler', stats?.overdue, Icons.alarm_outlined, AppColors.error),
          ],
        ),
        if (_calendar.statsFailed)
          TextButton.icon(
            onPressed: _calendar.loadStats,
            icon: const Icon(Icons.refresh),
            label: const Text('İstatistikler alınamadı. Tekrar dene'),
          ),
      ],
    );
  }

  Widget _stat(CalendarGroup group, String label, int? value, IconData icon, Color color) => Expanded(
    child: DashboardCard(
      onTap: () => _showGroup(group, label),
      outlined: true,
      child: Row(
        children: [
          DashboardIcon(icon, color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_calendar.statsLoading)
                  SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      color: color,
                      strokeWidth: 2,
                      semanticsLabel: '$label yükleniyor',
                    ),
                  )
                else
                  Text(value?.toString() ?? '—', style: _heading.copyWith(fontSize: 21)),
                Text(
                  label,
                  style: const TextStyle(fontSize: 12, height: 1.2, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  void _showGroup(CalendarGroup group, String title) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: .75,
        child: ListenableBuilder(
          listenable: _calendar,
          builder: (context, _) {
            final items = _calendar.group(group);
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(title, style: _heading),
                const SizedBox(height: 12),
                if (_calendar.itemsLoading)
                  const LinearProgressIndicator()
                else if (_calendar.itemsFailed)
                  TextButton(
                    onPressed: _calendar.loadItems,
                    child: const Text('Görevler alınamadı. Tekrar dene'),
                  )
                else if (items.isEmpty)
                  const Text('Bu grupta görev yok.')
                else
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _currentCard(item,
                          maintenance: group == CalendarGroup.maintenance, inSheet: true),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showFilters() {
    final draft = Map<String, String>.of(_calendar.filters);
    final tasks = _calendar.visibleTasks.toList();
    final customers = <String, String>{
      for (final t in tasks)
        if (t.customerId != null && t.customerName != null) '${t.customerId}': t.customerName!,
    };
    final elevators = <String, String>{
      for (final t in tasks)
        if (t.elevatorId != null && t.elevatorCode != null) '${t.elevatorId}': t.elevatorCode!,
    };
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, update) {
          Widget field(String key, String label, Map<String, String> options) =>
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InputDecorator(
                  decoration: InputDecoration(labelText: label),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: options.containsKey(draft[key]) ? draft[key] : '',
                      isDense: true,
                      isExpanded: true,
                      items: [
                        const DropdownMenuItem(value: '', child: Text('Tümü')),
                        for (final option in options.entries)
                          DropdownMenuItem(value: option.key, child: Text(option.value)),
                      ],
                      onChanged: (value) => update(() {
                        if (value == null || value.isEmpty) {
                          draft.remove(key);
                        } else {
                          draft[key] = value;
                        }
                      }),
                    ),
                  ),
                ),
              );
          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Takvim Filtreleri', style: _heading),
              const SizedBox(height: 20),
              field('type', 'Görev türü', const {
                'bakim': 'Bakım', 'ariza': 'Arıza', 'servis': 'Servis',
              }),
              field('status', 'Görev durumu', taskStatusLabels),
              field('priority', 'Öncelik', taskPriorities),
              field('customer', 'Müşteri', customers),
              field('elevator', 'Asansör', elevators),
              FilledButton(
                onPressed: () {
                  _calendar.applyFilters(draft);
                  Navigator.pop(sheet);
                },
                child: const Text('Filtreleri Uygula'),
              ),
              TextButton(
                onPressed: () {
                  _calendar.applyFilters(const {});
                  Navigator.pop(sheet);
                },
                child: const Text('Filtreleri Temizle'),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _planAlerts() {
    final alerts = _calendar.alertsForRange();
    return [
      const SizedBox(height: 16),
      const Text('Plan Uyarıları', style: _heading),
      for (final alert in alerts)
        DashboardCard(
          outlined: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${alert.first.number} • ${alert.second.number}'),
              Text(formatTaskDate(DateTime.parse(alert.first.scheduled))),
              if (alert.sameStart)
                DashboardTag('Aynı başlangıç saati • ${alert.first.startTime}', AppColors.info),
              if (alert.overlap)
                const DashboardTag('Planlanan saatler çakışıyor', AppColors.error),
            ],
          ),
        ),
      if (alerts.isEmpty)
        const Text('Görüntülenen aralıkta doğrulanmış saat uyarısı yok.'),
      const Text('Bitiş saati eksikse çakışma doğrulanamaz.'),
      const SizedBox(height: 12),
      const Text('Plan Değişiklikleri', style: _heading),
      const Text('İşlem geçmişinde plan değişiklikleri ayrı olarak tanımlanmıyor.'),
    ];
  }

  List<Widget> _timeline() {
    final tasks = _calendar.tasksOn(_selected);
    return [
      Text('${tasks.length} planlanan görev'),
      const SizedBox(height: 12),
      if (tasks.isEmpty)
        DashboardCard(
          child: Center(child: Text(_calendar.filters.isEmpty
              ? 'Bu Tarihte Göreviniz Yok'
              : 'Bu tarihte filtrelere uygun görev yok.')),
        ),
      if (_view == _CalendarView.daily)
        ..._hourlyEntries(tasks)
      else
        for (final task in tasks) _timelineEntry(task),
    ];
  }

  Iterable<Widget> _hourlyEntries(List<CalendarTask> tasks) sync* {
    final byHour = <String?, List<CalendarTask>>{};
    for (final task in tasks) {
      final hour = task.startTime?.substring(0, 2);
      byHour.putIfAbsent(hour, () => <CalendarTask>[]).add(task);
    }
    for (var hour = 0; hour < 24; hour++) {
      final label = hour.toString().padLeft(2, '0');
      final entries = byHour[label];
      if (entries != null) {
        yield* entries.map(_timelineEntry);
      } else {
        yield SizedBox(
          height: 52,
          child: Row(
            children: [
              Text('$label:00'),
              const SizedBox(width: 12),
              const Expanded(child: Divider(color: AppColors.border)),
            ],
          ),
        );
      }
    }
    yield* (byHour[null] ?? const <CalendarTask>[]).map(_timelineEntry);
  }

  Widget _timelineEntry(CalendarTask task) {
    final color = switch (task.type) {
      'bakim' => AppColors.teal,
      'ariza' => const Color(0xFFF97316),
      'kontrol' || 'servis' => AppColors.info,
      _ => AppColors.muted,
    };
    final type = task.type == 'servis' ? 'Servis' : taskTypes[task.type] ?? task.type;
    final start = task.startTime;
    final end = task.endTime;
    final location = task.location?.trim();
    return Stack(
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          left: 56,
          child: Container(width: 2, color: AppColors.border),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 48,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (start != null)
                    Text(start, style: _heading.copyWith(fontSize: 14)),
                  if (end != null) Text(end, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 5, 10, 0),
              child: CircleAvatar(radius: 5, backgroundColor: color),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DashboardCard(
                  outlined: true,
                  onTap: () => widget.onTask(task.id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          DashboardIcon(taskTypeIcon(task.type), color),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(type, style: _heading.copyWith(fontSize: 15)),
                                Text([task.number, if (task.title != null) task.title!].join(' • ')),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, semanticLabel: 'Görev detayı'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (task.customerName != null) Text(task.customerName!),
                      if (task.elevatorCode != null) Text(task.elevatorCode!),
                      if (start != null || end != null)
                        Text([
                          if (start != null) 'Başlangıç $start',
                          if (end != null) 'Bitiş $end',
                        ].join(' • ')),
                      if (location != null && location.isNotEmpty) Text(location),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          DashboardTag(
                            taskStatusLabels[task.status] ?? task.status,
                            taskStatusColor(task.status),
                          ),
                          if (task.priority case final priority?)
                            DashboardTag(
                              taskPriorities[priority] ?? priority,
                              taskPriorityColor(priority),
                            ),
                        ],
                      ),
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

  Widget _viewSelector() => Container(
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        for (final view in _CalendarView.values)
          Expanded(
            child: Semantics(
              selected: view == _view,
              child: TextButton(
                onPressed: () {
                  if (_view == view) return;
                  setState(() {
                    _view = view;
                    _month = DateTime(_selected.year, _selected.month);
                  });
                  _load();
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  backgroundColor: view == _view ? AppColors.navy : null,
                  foregroundColor: view == _view ? AppColors.white : AppColors.muted,
                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(view.label),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _dayCell(DateTime date, DateTime today) {
    final selected = DateUtils.isSameDay(date, _selected);
    final isToday = DateUtils.isSameDay(date, today);
    final types = _calendar.typesOn(date);
    final dots = <Color>[
      if (types.contains('bakim')) AppColors.teal,
      if (types.contains('ariza')) const Color(0xFFF97316),
      if (types.contains('kontrol') || types.contains('servis')) AppColors.info,
    ];
    final radius = BorderRadius.circular(9);
    return Semantics(
      label: '${_dateLabel(date)}${isToday ? ', bugün' : ''}',
      selected: selected,
      button: true,
      child: Opacity(
        opacity: _view == _CalendarView.monthly && date.month != _month.month
            ? .42
            : 1,
        child: InkWell(
          onTap: () => _select(date),
          borderRadius: radius,
          child: Container(
            margin: const EdgeInsets.all(2),
            constraints: const BoxConstraints(minHeight: 42),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.navy : null,
              border: isToday ? Border.all(color: AppColors.teal, width: 2) : null,
              borderRadius: radius,
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: selected ? AppColors.white : AppColors.navy,
                      fontWeight: selected || isToday ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  if (_view == _CalendarView.monthly)
                    SizedBox(
                      height: 8,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final color in dots)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 1),
                              child: CircleAvatar(radius: 2.5, backgroundColor: color),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
