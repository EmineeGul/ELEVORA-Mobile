import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/errors/auth_failure.dart';
import '../../models/task_list.dart';
import '../../providers/task_list_provider.dart';
import '../../widgets/dashboard_task_cards.dart';
import '../../widgets/task_list_card.dart';
import 'task_filter_sheet.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key, required this.tasks, required this.onTask});
  final TaskListProvider tasks;
  final ValueChanged<int> onTask;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late final _search = TextEditingController(text: _tasks.search);
  final _scroll = ScrollController();
  TaskListProvider get _tasks => widget.tasks;

  @override
  void initState() {
    super.initState();
    _tasks.addListener(_syncSearch);
    _scroll.addListener(_nearEnd);
  }

  void _syncSearch() {
    if (_search.text != _tasks.search) _search.text = _tasks.search;
  }

  void _nearEnd() {
    if (_scroll.position.extentAfter < 400 && _tasks.nextFailure == null) {
      _tasks.more();
    }
  }

  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _tasks.removeListener(_syncSearch);
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _showFilters() async {
    final result = await showModalBottomSheet<(TaskFilters, bool)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TaskFilterSheet(
        filters: _tasks.filters,
        customers: _tasks.customers,
        companyDate: _tasks.page?.companyDate,
      ),
    );
    if (!mounted || result == null) return;
    _top();
    _tasks.apply(result.$1, clearSearch: result.$2);
  }

  void _apply(TaskFilters value, {bool clearSearch = false}) {
    _top();
    _tasks.apply(value, clearSearch: clearSearch);
  }

  Map<String, String> _chips() {
    final values = _tasks.filters.values;
    return {
      if (values['status'] case final status?) 'status': taskStatuses[status]!,
      if (values['type'] case final type?) 'type': taskTypes[type]!,
      if (values['priority'] case final priority?)
        'priority': taskPriorities[priority]!,
      if (values['customerId'] case final customer?)
        'customerId': 'Müşteri #$customer',
      if (values['range'] case final range?)
        'range': range == 'custom'
            ? "${values['dateFrom']} – ${values['dateTo']}"
            : values.containsKey('dashboardToday')
            ? 'Ana sayfa • Bugün'
            : taskDateRanges[range]!,
      if (values['urgent'] != null) 'urgent': 'Aktif yüksek ve kritik',
    };
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _tasks,
    builder: (context, _) {
      final chips = _chips();
      final advancedCount = chips.keys
          .where(
            (key) =>
                key != 'status' ||
                !quickTaskStatuses.contains(_tasks.filters.values['status']),
          )
          .length;
      final page = _tasks.page;
      return RefreshIndicator(
        onRefresh: _tasks.refresh,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Görevlerim',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Text(
                      'Size atanan bakım, arıza ve servis görevlerini takip edin.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _search,
                            maxLength: 240,
                            textInputAction: TextInputAction.search,
                            onChanged: (value) {
                              _top();
                              _tasks.searchFor(value);
                            },
                            onSubmitted: (_) => _tasks.refresh(),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: 'Görev, müşteri veya asansör ara...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _tasks.search.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Aramayı temizle',
                                      onPressed: () => _apply(
                                        _tasks.filters,
                                        clearSearch: true,
                                      ),
                                      icon: const Icon(Icons.close),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.outlined(
                          onPressed: _showFilters,
                          tooltip: 'Görevleri Filtrele',
                          icon: Badge(
                            isLabelVisible: advancedCount > 0,
                            label: Text('$advancedCount'),
                            child: const Icon(Icons.tune),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final status in quickTaskStatuses)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _quick(status, page),
                            ),
                        ],
                      ),
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        if (page != null && !_tasks.loading)
                          Text('${page.total} görev bulundu'),
                        PopupMenuButton<String>(
                          tooltip: 'Görevleri sırala',
                          initialValue: _tasks.sort,
                          onSelected: (value) {
                            _top();
                            _tasks.order(value);
                          },
                          itemBuilder: (_) => [
                            for (final entry in taskSorts.entries)
                              PopupMenuItem(
                                value: entry.key,
                                child: Text(entry.value),
                              ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text('↕ ${taskSorts[_tasks.sort]}'),
                          ),
                        ),
                      ],
                    ),
                    if (chips.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final chip in chips.entries)
                            InputChip(
                              label: Text(chip.value),
                              onDeleted: () =>
                                  _apply(_tasks.filters.change(chip.key, null)),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            if (_tasks.loading)
              const SliverToBoxAdapter(child: LinearProgressIndicator())
            else if (_tasks.failure case final failure?)
              SliverToBoxAdapter(
                child: _message(
                  _failureText(failure),
                  action: _tasks.refresh,
                  actionLabel: 'Tekrar Dene',
                ),
              )
            else if (page != null && page.total == 0)
              SliverToBoxAdapter(
                child: chips.isEmpty && _tasks.search.trim().isEmpty
                    ? _message('Henüz size atanmış bir görev bulunmuyor.')
                    : _message(
                        'Görev bulunamadı',
                        detail: _tasks.search.trim().isEmpty
                            ? 'Seçili filtrelere uygun görev bulunmamaktadır.'
                            : 'Aramanıza uygun görev bulunmamaktadır.',
                        action: () =>
                            _apply(const TaskFilters(), clearSearch: true),
                        actionLabel: 'Filtreleri Temizle',
                      ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: _tasks.items.length,
                  itemBuilder: (context, index) {
                    final item = _tasks.items[index];
                    return Padding(
                      key: ValueKey(item.task.id),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TaskListCard(
                        item,
                        () => widget.onTask(item.task.id),
                      ),
                    );
                  },
                ),
              ),
            if (!_tasks.loading && page?.hasNext == true)
              SliverToBoxAdapter(
                child: _tasks.loadingNext
                    ? const Center(child: CircularProgressIndicator())
                    : _message(
                        _tasks.nextFailure == null
                            ? ''
                            : _failureText(_tasks.nextFailure!),
                        action: _tasks.more,
                        actionLabel: _tasks.nextFailure == null
                            ? 'Daha Fazla Yükle'
                            : 'Tekrar Dene',
                      ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      );
    },
  );

  Widget _quick(String status, TaskPage? page) {
    final selected = (_tasks.filters.values['status'] ?? 'all') == status;
    final label = taskStatuses[status] ?? 'Tümü';
    final count = page?.counts[status];
    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      backgroundColor: AppColors.white,
      selectedColor: AppColors.navy,
      labelStyle: TextStyle(color: selected ? AppColors.white : AppColors.navy),
      label: Text(count == null ? label : '$label ($count)'),
      onSelected: (_) => _apply(
        _tasks.filters.change('status', status == 'all' ? null : status),
      ),
    );
  }

  String _failureText(AuthFailure failure) => switch (failure) {
    AuthFailure.invalidCredentials => 'Oturumunuz sona erdi.',
    AuthFailure.forbidden ||
    AuthFailure.connection ||
    AuthFailure.timeout => failure.message,
    _ => 'Görevler yüklenemedi.',
  };

  Widget _message(
    String title, {
    String? detail,
    VoidCallback? action,
    String? actionLabel,
  }) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        if (title.isNotEmpty) Text(title, textAlign: TextAlign.center),
        if (detail != null) Text(detail, textAlign: TextAlign.center),
        if (action != null)
          TextButton(onPressed: action, child: Text(actionLabel!)),
      ],
    ),
  );
}
