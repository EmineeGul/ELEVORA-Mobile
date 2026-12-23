import 'package:flutter/material.dart';
import 'operation_summary_screen.dart';
import 'attachment_screen.dart';
import 'material_management_screen.dart';
import '../../repositories/task_detail_repository.dart';
import '../../providers/attachment_provider.dart';

import '../../core/constants/app_colors.dart';
import '../../models/maintenance_operation.dart';
import '../../models/task_list.dart';
import '../../providers/maintenance_provider.dart';
import '../../repositories/maintenance_repository.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/dashboard_task_cards.dart';
import '../../widgets/task_presentation.dart';
import '../../widgets/task_operation_widgets.dart';

const _severity = {
  'LOW': 'Düşük',
  'MEDIUM': 'Orta',
  'HIGH': 'Yüksek',
  'CRITICAL': 'Kritik',
};
const _interventions = {
  'RESOLVED': 'Giderildi',
  'TEMPORARY': 'Geçici müdahale yapıldı',
  'REQUIRED': 'Ek müdahale gerekli',
};
const _results = {
  'SUITABLE': 'Uygun',
  'NONCONFORMING': 'Uygunsuz',
  'NOT_APPLICABLE': 'Uygulanamaz',
};
const _assessments = {
  'SUITABLE': 'Uygun',
  'FOLLOW_UP': 'Ek müdahale gerekli',
  'UNSAFE': 'Kullanıma uygun değil',
};
const _assessmentDescriptions = {
  'SUITABLE': 'Kontroller, devam eden bir uygunsuzluk göstermiyor.',
  'FOLLOW_UP':
      'Güvenli kullanımı engellemeyen bir bulgu için ek müdahale öneriliyor.',
  'UNSAFE':
      'Güvenli kullanım için müdahale veya yeniden değerlendirme gerekiyor.',
};
const _operations = {
  'MECHANICAL': 'Genel mekanik kontrol yapıldı',
  'ELECTRICAL': 'Elektriksel kontroller gerçekleştirildi',
  'DOORS': 'Kapı sistemleri kontrol edildi',
  'CLEANING': 'Temizlik işlemi yapıldı',
  'LUBRICATION': 'Yağlama işlemi yapıldı',
  'ADJUSTMENTS': 'Gerekli ayarlamalar gerçekleştirildi',
  'SAFETY': 'Güvenlik kontrolleri gerçekleştirildi',
  'FUNCTIONAL_TESTS': 'Fonksiyon testleri gerçekleştirildi',
};
const _photoCategories = {
  ...maintenanceCategories,
  'GENEL': 'Genel Durum',
  'ARIZA': 'Uygunsuzluk fotoğrafı',
  'DIGER': 'Diğer',
};

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({
    super.key,
    required this.taskId,
    this.finishOnOpen = false,
    required this.repository,
    required this.unread,
  });

  final int taskId;
  final bool finishOnOpen;
  final MaintenanceRepository repository;
  final int unread;

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  String? _materialSummary;
  Future<void> _openMaterials() async {
    final Object repo = widget.repository;
    if (repo is! TaskResources) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MaterialManagementScreen(
          _form.data!.task,
          repo.materials(widget.taskId),
          repo.attachments(widget.taskId),
        ),
      ),
    );
    if (!mounted || result == null) return;
    setState(() => _materialSummary = result.summary);
    if (result.target != null) await _leave(result.target);
  }

  List<Map<String, dynamic>>? _files;
  Future<void> _openFiles() async {
    final Object repo = widget.repository;
    if (repo is! TaskResources) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AttachmentScreen(_form.data!.task, repo.attachments(widget.taskId)),
      ),
    );
    if (!mounted || result == null) return;
    setState(() => _files = result.files);
    if (result.target != null) await _leave(result.target);
  }

  late final MaintenanceProvider _form;
  final _categoryControllers = <int, ExpansibleController>{};
  final _itemKeys = <int, GlobalKey>{};
  bool _leaving = false;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _form = MaintenanceProvider(widget.taskId, widget.repository);
    _form.addListener(_sessionChanged);
    _loadForm();
  }

  Future<void> _loadForm() async {
    await _form.load();
    if (mounted &&
        _form.data?.editable == false &&
        widget.repository is ReportRepository) {
      await _verify();
      return;
    }
    if (mounted &&
        widget.finishOnOpen &&
        _form.data?.editable == true &&
        _form.data?.task.paused != true) {
      await _verify(finish: true);
    }
  }

  void _sessionChanged() {
    if (_form.sessionExpired && mounted) {
      Navigator.pop(context, 'sessionExpired');
    }
  }

  @override
  void dispose() {
    for (final controller in _categoryControllers.values) {
      controller.dispose();
    }
    _form.dispose();
    super.dispose();
  }

  Future<void> _leave([Object? destination]) async {
    if (_leaving || _form.saving || _checking) return;
    _leaving = true;
    _form.leaving = true;
    try {
      await _form.waitForDraft();
      if (!mounted || _form.sessionExpired) return;
      if (_form.dirty) {
        final choice = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Kaydedilmemiş Değişiklikler'),
            content: const Text(
              'Bu ekrandan ayrılmadan önce taslağınızı kaydedebilirsiniz.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('İşleme Dön'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Kaydetmeden Çık'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Kaydet ve Çık'),
              ),
            ],
          ),
        );
        if (!mounted || choice == null || choice && !await _form.save()) return;
      }
      if (mounted) Navigator.pop(context, destination);
    } finally {
      _leaving = false;
      _form.leaving = false;
    }
  }

  Future<void> _verify({bool finish = false}) async {
    if (_checking) return;
    setState(() => _checking = true);
    try {
      final Object repo = widget.repository;
      if (repo is ReportRepository) {
        if (finish && repo is DeliveryRepository) {
          final issues=await _form.verify();
          if(!mounted || issues==null)return;
          if(issues.isNotEmpty){
            await confirmTaskSubmission(context,issues);
            return;
          }
        } else if ((_form.dirty || _form.autosaving) && !await _form.save()) {
          return;
        }
        if (!mounted) return;
        final result = await Navigator.push<Object>(
          context,
          MaterialPageRoute<Object>(
            builder: (_) => OperationSummaryScreen(widget.taskId, repo,finish:finish),
          ),
        );
        if (!mounted) return;
        if (result != null && result != 'technical') {
          Navigator.pop(context, result);
        } else {
          await _form.load();
        }
        return;
      }
      final errors = await _form.verify();
      if (!mounted || errors == null) return;
      final confirmed = await confirmTaskSubmission(context, errors);
      if (confirmed && mounted && await _form.submit() && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Görev yönetici onayına gönderildi.')),
        );
        Navigator.pop(context, 'submitted');
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _form,
    builder: (context, _) => PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: AppShell(
        tab: AppTab.tasks,
        onSelected: (tab) => _leave(tab),
        appBar: ElevoraAppBar(
          title: 'Bakım İşlemi',
          unread: _form.data?.task.unread ?? widget.unread,
          onNotifications: () => _leave('notifications'),
          onBack: _leave,
        ),
        pages: const [],
        detail: _form.data == null ? _loading() : _content(_form.data!),
      ),
    ),
  );

  Widget _loading() => Center(
    child: _form.loading
        ? const CircularProgressIndicator()
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_form.error ?? 'Bakım formu yüklenemedi.'),
              TextButton(
                onPressed: _form.load,
                child: const Text('Tekrar Dene'),
              ),
            ],
          ),
  );

  bool get _canEdit =>
      _form.editable && !_form.saving && !_checking;

  Widget _content(MaintenanceOperation data) {
    final items = _form.items.toList();
    final task = data.task.item.task;
    final counts = <String, int>{};
    for (final item in items.where(_form.counted)) {
      counts.update(
        _form.result(item.id)!,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    final answered = counts.values.fold<int>(0, (sum, count) => sum + count);
    final progress = items.isEmpty ? 0.0 : answered / items.length;
    final readinessIssues = _form.readinessIssues;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TaskOperationCard('Bakım · ${task.number}', [
                  Text(task.title),
                  if (task.customerId case final id?)
                    Text('Müşteri numarası $id'),
                  if (task.elevatorId case final id?)
                    Text('Asansör numarası $id'),
                  if (data.task.technician case final technician?)
                    Text(technician),
                  Wrap(
                    spacing: 8,
                    children: [
                      Text(
                        taskStatusLabels[task.status] ?? task.status,
                        style: TextStyle(color: taskStatusColor(task.status)),
                      ),
                      Text(
                        taskPriorities[task.priority] ?? task.priority,
                        style: TextStyle(
                          color: taskPriorityColor(task.priority),
                        ),
                      ),
                    ],
                  ),
                ]),
                TaskOperationCard('Bakım süresi', [
                  if (data.startedAt case final startedAt?)
                    TaskElapsedTime(
                      milliseconds: data.task.milliseconds,
                      running: data.task.running,
                      startedAt: startedAt,
                    ),
                  if (data.editable && !data.task.paused)
                    FilledButton.icon(
                      onPressed: _canEdit ? ()=>_verify(finish:true) : null,
                      icon: const Icon(Icons.task_alt),
                      label: const Text('Görevi Bitir'),
                    ),
                  if (data.task.planning.startedAt case final startedAt?)
                    Text('Başlangıç ${formatTaskDate(startedAt)}'),
                ]),
                TaskOperationCard(
                  'Bakım ilerlemesi · %${(progress * 100).round()}',
                  [
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        for (final result in _results.entries)
                          Text('${result.value} ${counts[result.key] ?? 0}'),
                        Text('Bekleyen ${items.length - answered}'),
                      ],
                    ),
                  ],
                ),
                TaskOperationCard('Bakım kontrol listesi', [
                  if (items.isEmpty)
                    const Text(
                      'Bu bakım görevine henüz kontrol listesi atanmamıştır.',
                    ),
                  for (final category in data.categories) _category(category),
                ]),
                TaskOperationCard(
                  'Tespit edilen uygunsuzluklar',
                  _issues(data),
                ),
                TaskOperationCard('Yapılan bakım işlemleri', [
                  for (final operation in _operations.entries)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(operation.value),
                      value: _selectedOperations.contains(operation.key),
                      onChanged: !_canEdit
                          ? null
                          : (selected) {
                              final operations = _selectedOperations.toSet();
                              selected == true
                                  ? operations.add(operation.key)
                                  : operations.remove(operation.key);
                              _form.setField('operations', operations.toList());
                            },
                    ),
                  _field('Diğer yapılan işlemler', 'otherOperations'),
                ]),
                TaskOperationCard('Teknisyen açıklamaları', [
                  _field(
                    'Açıklamalar',
                    'notes',
                    hint:
                        'Bakım sırasında yapılan işlemleri, gözlemlerinizi ve gerekli açıklamaları yazınız...',
                  ),
                ]),
                TaskOperationCard('Bakım fotoğrafları', [
                  if (_files == null && data.photos.isEmpty)
                    const Text('Henüz bakım fotoğrafı kaydedilmedi.'),
                  for (final photo
                      in _files?.where((f) => !document(f)) ?? data.photos)
                    Text(
                      '${_photoCategories[photo['category']] ?? 'Fotoğraf'} · ${photo['name']}',
                    ),
                  if (_files != null)
                    Text(
                      '${_files!.where((f) => !document(f)).length} fotoğraf · ${_files!.where(document).length} belge',
                    ),
                  if (widget.repository is TaskResources)
                    TextButton.icon(
                      onPressed: _openFiles,
                      icon: const Icon(Icons.collections_outlined),
                      label: const Text('Fotoğraf ve Belgeler'),
                    ),
                ]),
                TaskOperationCard('Kullanılan malzemeler', [
                  if (_materialSummary != null) Text(_materialSummary!),
                  if (widget.repository is TaskResources)
                    TextButton.icon(
                      onPressed: _openMaterials,
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: const Text('Malzeme ve Parçalar'),
                    ),
                  if (_materialSummary == null && data.materials.isEmpty)
                    const Text('Henüz kullanılan malzeme kaydedilmedi.'),
                  if (_materialSummary == null)
                    for (final material in data.materials)
                      Text(
                        '${material['name']} · ${material['quantity']} ${material['unit']}',
                      ),
                ]),
                TaskOperationCard('Genel bakım değerlendirmesi', [
                  _choice(
                    'Saha bakım değerlendirmesi',
                    _form.fields['assessment'],
                    _assessments,
                    (value) => _form.setField('assessment', value),
                    allowed: _form.allowedAssessments,
                  ),
                  if (_assessmentDescriptions[_form.fields['assessment']]
                      case final description?)
                    Text(description),
                  const Text(
                    'Bu değerlendirme saha bakım raporuna aittir. Resmi muayene veya yasal uygunluk belgesi yerine geçmez.',
                  ),
                ]),
                TaskOperationCard('Ek müdahale ihtiyacı', [
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Ek servis veya arıza müdahalesi gerekiyor.',
                    ),
                    value: _form.fields['followUp'] == true,
                    onChanged: !_canEdit
                        ? null
                        : (value) => _form.setField('followUp', value ?? false),
                  ),
                  if (_form.fields['followUp'] == true) ...[
                    _field('Ek müdahale açıklaması', 'followUpNotes'),
                    _choice(
                      'Önerilen öncelik',
                      _form.fields['followUpPriority'],
                      _severity,
                      (value) => _form.setField('followUpPriority', value),
                    ),
                    OutlinedButton.icon(
                      onPressed: _canEdit ? _date : null,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        _form.fields['followUpDate'] as String? ??
                            'Önerilen müdahale tarihi',
                      ),
                    ),
                  ],
                ]),
                TaskOperationCard('Kayıt durumu', [
                  if (!data.editable) const Text('Salt okunur bakım kaydı.'),
                  Text(
                    _form.saving || _form.autosaving
                        ? 'Kaydediliyor…'
                        : _form.error ??
                              (_form.dirty
                                  ? 'Kaydedilmemiş değişiklikler var.'
                                  : 'Tüm değişiklikler kaydedildi.'),
                  ),
                  if (data.savedAt case final savedAt?)
                    Text('Son kayıt ${formatTaskDate(savedAt.toLocal())}'),
                  if (data.editable &&
                      items.isNotEmpty &&
                      readinessIssues.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text('İşlem özeti için eksik bilgiler'),
                    for (final issue in readinessIssues) Text('• $issue'),
                  ],
                ]),
              ],
            ),
          ),
        ),
        if (_form.error case final error?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ),
        if (data.editable && !data.task.paused)
          Material(
            color: AppColors.white,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _canEdit ? _form.save : null,
                      child: const Text(
                        'Taslak Kaydet',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed:
                          _canEdit &&
                              (widget.repository is ReportRepository ||
                                  readinessIssues.isEmpty)
                          ? _verify
                          : null,
                      child: const Text(
                        'İşlem Özetine Geç',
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

  List<String> get _selectedOperations =>
      List<String>.from(_form.fields['operations'] as List? ?? []);

  Widget _category(MaintenanceCategory category) => ExpansionTile(
    key: ValueKey(category.id),
    controller: _categoryControllers.putIfAbsent(
      category.id,
      ExpansibleController.new,
    ),
    leading: const Icon(Icons.checklist_outlined),
    title: Text(category.title),
    subtitle: Text(
      '${category.items.where(_form.counted).length}/${category.items.length}',
    ),
    maintainState: true,
    children: [for (final item in category.items) _item(item)],
  );

  Widget _item(MaintenanceItem item) {
    final answer = _form.answers[item.id] ?? const <String, dynamic>{};
    final result = answer['result'];
    return Padding(
      key: _itemKeys.putIfAbsent(item.id, GlobalKey.new),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${item.title}${item.required ? ' • Zorunlu' : ''}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (item.description case final description?) Text(description),
          const SizedBox(height: 6),
          _choice(
            'Kontrol sonucu',
            result,
            _results,
            (value) => _form.setAnswer(item.id, 'result', value),
            allowed: {
              if (_form.canChangeResult(item.id)) ...[
                'SUITABLE',
                if (item.allowsNotApplicable) 'NOT_APPLICABLE',
              ],
              'NONCONFORMING',
            },
          ),
          if (result == 'NOT_APPLICABLE')
            _field(
              item.required
                  ? 'Uygulanamaz gerekçesi • Zorunlu'
                  : 'Uygulanamaz gerekçesi',
              'explanation',
              item: item,
            ),
          if (result == 'NONCONFORMING') ...[
            if (answer['severity'] == 'CRITICAL')
              const Text(
                'Kritik uygunsuzluk',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            _field('Tespit edilen sorun', 'explanation', item: item),
            _choice(
              'Uygunsuzluk seviyesi',
              answer['severity'],
              _severity,
              (value) => _form.setAnswer(item.id, 'severity', value),
            ),
            _choice(
              'Müdahale durumu',
              answer['intervention'],
              _interventions,
              (value) => _form.setAnswer(item.id, 'intervention', value),
            ),
            _choice(
              'Güvenli kullanımı engelliyor mu?',
              answer['blocksSafeUse']?.toString(),
              const {'true': 'Evet', 'false': 'Hayır'},
              (value) =>
                  _form.setAnswer(item.id, 'blocksSafeUse', value == 'true'),
            ),
            if (answer['intervention'] == 'RESOLVED') ...[
              _field('Giderilme açıklaması', 'resolution', item: item),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Gerekli yeniden kontroller gerçekleştirildi',
                ),
                value: answer['retested'] == true,
                onChanged: _canEdit
                    ? (value) =>
                          _form.setAnswer(item.id, 'retested', value ?? false)
                    : null,
              ),
            ],
            Text(
              'Göreve ait uygunsuzluk fotoğrafları · ${(_files ?? _form.data!.photos).where((photo) => const {'ARIZA', 'UYGUNSUZLUK'}.contains(photo['category'])).length}',
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _issues(MaintenanceOperation data) {
    final widgets = [
      for (final category in data.categories)
        for (final item in category.items)
          if (_form.result(item.id) == 'NONCONFORMING')
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.title),
              subtitle: Text(
                [
                  _form.answers[item.id]?['explanation'] ??
                      'Sorun açıklaması bekleniyor',
                  _severity[_form.answers[item.id]?['severity']] ??
                      'Seviye bekleniyor',
                  _interventions[_form.answers[item.id]?['intervention']] ??
                      'Müdahale durumu bekleniyor',
                ].join(' · '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                _categoryControllers[category.id]?.expand();
                await Future<void>.delayed(const Duration(milliseconds: 250));
                final target = _itemKeys[item.id]?.currentContext;
                if (mounted && target != null && target.mounted) {
                  await Scrollable.ensureVisible(
                    target,
                    duration: const Duration(milliseconds: 250),
                  );
                }
              },
            ),
    ];
    return widgets.isEmpty
        ? [const Text('Şu ana kadar uygunsuzluk kaydedilmedi.')]
        : widgets;
  }

  Widget _field(
    String label,
    String key, {
    MaintenanceItem? item,
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextFormField(
      key: ValueKey((
        item?.id,
        key,
        item == null ? null : _form.result(item.id),
      )),
      initialValue:
          (item == null ? _form.fields[key] : _form.answers[item.id]?[key])
              as String?,
      enabled: _canEdit,
      minLines: 2,
      maxLines: 4,
      maxLength: 1000,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      onChanged: (value) => item == null
          ? _form.setField(key, value)
          : _form.setAnswer(item.id, key, value),
    ),
  );

  Widget _choice(
    String label,
    Object? value,
    Map<String, String> options,
    ValueChanged<String> change, {
    Set<String>? allowed,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          isDense: true,
          value: options.containsKey(value) ? value as String : null,
          hint: const Text('Seçiniz'),
          items: [
            for (final option in options.entries)
              DropdownMenuItem(
                value: option.key,
                enabled: allowed?.contains(option.key) ?? true,
                child: Text(option.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: !_canEdit
              ? null
              : (value) {
                  if (value != null) change(value);
                },
        ),
      ),
    ),
  );

  Future<void> _date() async {
    final initial = DateTime.tryParse(
      _form.fields['followUpDate'] as String? ?? '',
    );
    final date = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      helpText: 'Önerilen müdahale tarihi',
      cancelText: 'Vazgeç',
      confirmText: 'Seç',
      fieldLabelText: 'Tarih',
      firstDate: DateTime(1900),
      lastDate: DateTime(2199),
    );
    if (mounted && date != null) {
      _form.setField('followUpDate', taskDateParameter(date));
    }
  }
}
