import 'package:flutter/material.dart';
import 'operation_summary_screen.dart';
import 'attachment_screen.dart';
import 'material_management_screen.dart';
import '../../repositories/task_detail_repository.dart';
import '../../providers/attachment_provider.dart';

import '../../core/constants/app_colors.dart';
import '../../models/fault_service_operation.dart';
import '../../models/maintenance_operation.dart';
import '../../models/task_list.dart';
import '../../providers/fault_service_provider.dart';
import '../../repositories/fault_service_repository.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/dashboard_task_cards.dart';
import '../../widgets/task_operation_widgets.dart';
import '../../widgets/task_presentation.dart';

const _severities = {
  'LOW': 'Düşük',
  'MEDIUM': 'Orta',
  'HIGH': 'Yüksek',
  'CRITICAL': 'Kritik',
};
const _results = {
  'PASSED': 'Başarılı',
  'FAILED': 'Başarısız',
  'NOT_APPLICABLE': 'Uygulanamaz',
  'NOT_PERFORMED': 'Gerçekleştirilemedi',
};
const _outcomes = {
  'FIXED': 'Arıza giderildi',
  'TEMPORARY': 'Geçici müdahale yapıldı',
  'UNRESOLVED': 'Arıza giderilemedi',
  'FURTHER_INSPECTION': 'İleri inceleme gerekli',
  'SERVICE_COMPLETED': 'Servis kontrolü gerçekleştirildi',
};
const _recommendations = {
  'REOPEN': 'Kullanıma açılması öneriliyor',
  'KEEP_OUT': 'Kullanım dışı kalması öneriliyor',
  'AUTHORIZED_REVIEW': 'Yetkili değerlendirmesi gerekli',
};
const _operations = {
  'INSPECTION': 'Arıza incelemesi yapıldı',
  'ELECTRICAL': 'Elektriksel kontroller',
  'MECHANICAL': 'Mekanik kontroller',
  'DOORS': 'Kapı sistemi kontrolü',
  'SENSORS': 'Sensör kontrolleri',
  'REPLACEMENT': 'Arızalı parça değişimi',
  'ADJUSTMENTS': 'Ayarlamalar',
  'CLEANING': 'Temizlik',
  'TESTS': 'Fonksiyon testleri',
  'OTHER': 'Diğer teknik müdahaleler',
};
const _photoTypes = {
  ...interventionCategories,
  'GENEL': 'Genel Durum',
  'ONCESI': 'Müdahale öncesi',
  'ARIZA': 'Arıza tespiti',
  'BAKIM': 'Müdahale sırasında',
  'SONRASI': 'Müdahale sonrası',
  'DIGER': 'Diğer',
};

class FaultServiceScreen extends StatefulWidget {
  const FaultServiceScreen({
    super.key,
    required this.taskId,
    this.finishOnOpen = false,
    required this.repository,
    required this.unread,
    required this.service,
  });

  final int taskId;
  final bool finishOnOpen;
  final FaultServiceRepository repository;
  final int unread;
  final bool service;

  @override
  State<FaultServiceScreen> createState() => _FaultServiceScreenState();
}

class _FaultServiceScreenState extends State<FaultServiceScreen> {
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

  late final FaultServiceProvider _form;
  bool _leaving = false;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _form = FaultServiceProvider(widget.taskId, widget.repository);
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
    _form.dispose();
    super.dispose();
  }

  bool get _editable =>
      _form.editable && !_form.saving && !_checking;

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
    builder: (context, _) {
      final data = _form.data;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave();
        },
        child: AppShell(
          tab: AppTab.tasks,
          onSelected: (tab) => _leave(tab),
          appBar: ElevoraAppBar(
            title: widget.service
                ? 'Servis Kontrolü'
                : 'Arıza ve Servis İşlemi',
            unread: data?.task.unread ?? widget.unread,
            onNotifications: () => _leave('notifications'),
            onBack: _leave,
          ),
          pages: const [],
          detail: data == null ? _loadState() : _content(data),
        ),
      );
    },
  );

  Widget _loadState() => Center(
    child: _form.loading
        ? const CircularProgressIndicator()
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_form.error ?? 'İşlem formu bulunamadı.'),
              TextButton(
                onPressed: _form.load,
                child: const Text('Tekrar Dene'),
              ),
            ],
          ),
  );

  Widget _content(FaultServiceOperation data) {
    final task = data.task.item.task;
    final stages = _form.stages;
    final progress = stages.values.where((done) => done).length / stages.length;
    final selected = List<String>.from(_form.fields['operations'] as List);
    return Column(
      children: [
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(12),
            children: [
              TaskOperationCard(task.number, [
                Text(task.title),
                Text(
                  data.service
                      ? 'Servis kontrolü görevi'
                      : 'Arıza müdahalesi görevi',
                ),
                if (task.customerId case final id?)
                  Text('Müşteri numarası $id'),
                if (task.elevatorId case final id?)
                  Text('Asansör numarası $id'),
                if (data.task.technician case final name?) Text(name),
                Wrap(
                  spacing: 12,
                  children: [
                    Text(
                      taskStatusLabels[task.status] ?? task.status,
                      style: TextStyle(color: taskStatusColor(task.status)),
                    ),
                    Text(
                      taskPriorities[task.priority] ?? task.priority,
                      style: TextStyle(color: taskPriorityColor(task.priority)),
                    ),
                  ],
                ),
              ]),
              if (task.priority == 'kritik' || task.priority == 'yuksek')
                TaskOperationCard(
                  task.priority == 'kritik'
                      ? 'Kritik öncelikli görev'
                      : 'Yüksek öncelikli görev',
                  [
                    const Text(
                      'Müdahale öncesinde güvenlik durumunu değerlendiriniz ve yetkili çalışma prosedürlerini uygulayınız.',
                    ),
                  ],
                ),
              TaskOperationCard('Müdahale süresi', [
                if (data.startedAt case final started?)
                  TaskElapsedTime(
                    milliseconds: data.task.milliseconds,
                    running: data.task.running,
                    startedAt: started,
                  ),
                if (data.editable && !data.task.paused)
                  FilledButton.icon(
                    onPressed: _editable ? ()=>_verify(finish:true) : null,
                    icon: const Icon(Icons.task_alt),
                    label: const Text('Görevi Bitir'),
                  ),
                if (data.task.planning.startedAt case final started?)
                  Text('Başlangıç ${formatTaskDate(started)}'),
              ]),
              TaskOperationCard(
                'İşlem ilerlemesi · %${(progress * 100).round()}',
                [
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 8),
                  for (final stage in stages.entries)
                    Text(
                      '${stage.key} · ${stage.value ? 'Tamamlandı' : 'Bekliyor'}',
                    ),
                ],
              ),
              TaskOperationCard(
                data.service ? 'Servis talebi' : 'Müşteri arıza bildirimi',
                [
                  if (data.report['reference'] case final reference?)
                    Text('Kayıt numarası $reference'),
                  Text(
                    data.report['description'] as String? ??
                        'Talep açıklaması bulunmuyor.',
                  ),
                ],
              ),
              TaskOperationCard('İlk inceleme', [
                _choice('Asansörün mevcut durumu', 'initialState', const {
                  'WORKING': 'Çalışıyor',
                  'IRREGULAR': 'Düzensiz çalışıyor',
                  'STOPPED': 'Çalışmıyor',
                  'OUT_OF_SERVICE': 'Kullanım dışı',
                }),
                _choice('Kabinde mahsur kalan kişi', 'entrapment', const {
                  'PRESENT': 'Var',
                  'NONE': 'Yok',
                  'UNVERIFIED': 'Henüz doğrulanmadı',
                }),
                if (_form.fields['entrapment'] == 'PRESENT')
                  const Text(
                    'Yetkili personele başvurunuz ve mevcut acil durum prosedürlerini uygulayınız.',
                    style: TextStyle(color: AppColors.error),
                  ),
                _field('İlk inceleme açıklaması', 'inspection'),
              ]),
              TaskOperationCard(
                data.service ? 'Servis değerlendirmesi' : 'Arıza teşhisi',
                [
                  if (data.service) ...[
                    _choice('Arıza tespit edildi mi?', 'faultFound', const {
                      'true': 'Evet',
                      'false': 'Hayır',
                    }, boolean: true),
                    _field('Servis değerlendirmesi', 'serviceEvaluation'),
                  ],
                  if (!data.service || _form.fields['faultFound'] == true) ...[
                    _choice('Arıza kategorisi', 'category', const {
                      'DOOR': 'Kapı sistemi',
                      'ELECTRICAL': 'Elektriksel',
                      'MECHANICAL': 'Mekanik',
                      'PANEL': 'Kontrol panosu',
                      'MOTOR_DRIVE': 'Motor ve sürücü',
                      'SENSOR': 'Sensör',
                      'SAFETY': 'Güvenlik sistemi',
                      'COMMUNICATION': 'Haberleşme',
                      'OTHER': 'Diğer',
                      'UNKNOWN': 'Henüz belirlenemedi',
                    }),
                    _field('Tespit edilen bileşen', 'component', max: 200),
                    _field('Arıza kodu', 'faultCode', max: 80),
                    _choice('Teşhis durumu', 'diagnosis', const {
                      'CONFIRMED': 'Kesin olarak tespit edildi',
                      'PRELIMINARY': 'Ön teşhis yapıldı',
                      'FURTHER_INSPECTION': 'İleri inceleme gerekli',
                      'UNKNOWN': 'Belirlenemedi',
                    }),
                    _choice('Arıza seviyesi', 'severity', _severities),
                    _field(
                      'Teşhis açıklaması veya belirlenememe gerekçesi',
                      'diagnosisNotes',
                    ),
                  ],
                ],
              ),
              TaskOperationCard('Yapılan teknik müdahaleler', [
                ExpansionTile(
                  title: const Text('Gerçekleştirilen işlemler'),
                  children: [
                    for (final operation in _operations.entries)
                      CheckboxListTile(
                        title: Text(operation.value),
                        value: selected.contains(operation.key),
                        onChanged: !_editable
                            ? null
                            : (value) {
                                final next = selected.toSet();
                                if (value == true) {
                                  next.add(operation.key);
                                } else {
                                  next.remove(operation.key);
                                }
                                _form.change('operations', next.toList());
                              },
                      ),
                  ],
                ),
                _field(
                  'Müdahale açıklaması veya müdahale yapılamama nedeni',
                  'interventionNotes',
                ),
              ]),
              TaskOperationCard('Müdahale sonrası kontroller', [
                if (_form.items.isEmpty)
                  const Text('Göreve henüz kontrol listesi atanmamıştır.'),
                for (final category in data.categories)
                  ExpansionTile(
                    key: PageStorageKey(category.id),
                    maintainState: true,
                    title: Text(category.title),
                    subtitle: Text(
                      '${category.items.where(_form.recorded).length}/${category.items.length} kaydedilebilir',
                    ),
                    children: [for (final item in category.items) _check(item)],
                  ),
              ]),
              TaskOperationCard('Kullanılan ve değiştirilen malzemeler', [
                if (_materialSummary != null) Text(_materialSummary!),
                if (widget.repository is TaskResources)
                  TextButton.icon(
                    onPressed: _openMaterials,
                    icon: const Icon(Icons.inventory_2_outlined),
                    label: const Text('Malzeme ve Parçalar'),
                  ),
                if (_materialSummary == null)
                  Text('${data.materials.length} kayıt'),
                if (_materialSummary == null)
                  for (final material in data.materials)
                    Text(
                      '${material['name']} · ${material['quantity']} ${material['unit']}',
                    ),
              ]),
              TaskOperationCard('Arıza ve servis fotoğrafları', [
                if (_files == null && data.photos.isEmpty)
                  const Text('Henüz fotoğraf kaydedilmedi.'),
                for (final photo
                    in _files?.where((f) => !document(f)) ?? data.photos)
                  Text(
                    '${_photoTypes[photo['category']] ?? 'Fotoğraf'} · ${photo['name']}',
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
              TaskOperationCard('Teknisyen açıklamaları', [
                _field('Ek gözlemler', 'notes'),
              ]),
              TaskOperationCard('Müdahale sonucu', [
                _choice(
                  'Sonuç',
                  'outcome',
                  _outcomes,
                  allowed: {
                    if (data.service && _form.fields['faultFound'] == false)
                      'SERVICE_COMPLETED'
                    else
                      'FIXED',
                    'TEMPORARY',
                    if (!data.service || _form.fields['faultFound'] == true)
                      'UNRESOLVED',
                    'FURTHER_INSPECTION',
                  },
                ),
                if (_form.fields['outcome'] == 'FIXED')
                  _field('Giderilme açıklaması', 'resolution'),
              ]),
              TaskOperationCard('Asansörün müdahale sonrası durumu', [
                _choice(
                  'Kullanım önerisi',
                  'recommendation',
                  _recommendations,
                  allowed: _form.recommendations,
                ),
                if (!_form.recommendations.contains('REOPEN'))
                  const Text(
                    'Güvenlik ve son kontrol bilgileri kullanıma açma önerisini desteklemiyor.',
                  ),
                const Text(
                  'Bu saha değerlendirmesi resmi muayene veya güvenlik sertifikası yerine geçmez.',
                ),
              ]),
              TaskOperationCard('Ek müdahale ve takip gereksinimi', [
                _choice(
                  'Ek servis müdahalesi gerekiyor mu?',
                  'followUp',
                  const {'true': 'Evet', 'false': 'Hayır'},
                  boolean: true,
                  allowed: _form.needsFollowUp ? {'true'} : null,
                ),
                if (_form.needsFollowUp)
                  const Text('Bu işlem kaydı için takip bilgisi gerekiyor.'),
                if (_form.fields['followUp'] == true) ...[
                  _choice('Takip nedeni', 'followUpReason', const {
                    'PART': 'Yedek parça',
                    'SPECIALIST': 'Uzman personel',
                    'INSPECTION': 'İleri inceleme',
                    'MANUFACTURER': 'Üretici desteği',
                    'SAFETY_REVIEW': 'Güvenlik değerlendirmesi',
                    'OTHER': 'Diğer',
                  }),
                  _field('Takip açıklaması', 'followUpNotes'),
                  _choice(
                    'Önerilen öncelik',
                    'followUpPriority',
                    taskPriorities,
                  ),
                  OutlinedButton(
                    onPressed: _editable ? _date : null,
                    child: Text(
                      _form.fields['followUpDate'] as String? ??
                          'Önerilen müdahale tarihi',
                    ),
                  ),
                ],
              ]),
              TaskOperationCard('Kayıt durumu', [
                Text(
                  _form.saving || _form.autosaving
                      ? 'Kaydediliyor…'
                      : _form.error ??
                            (_form.dirty
                                ? 'Kaydedilmemiş değişiklikler var.'
                                : 'Tüm değişiklikler kaydedildi.'),
                ),
                if (data.savedAt case final date?)
                  Text('Son kayıt ${formatTaskDate(date.toLocal())}'),
                if (!data.editable) const Text('Bu kayıt salt okunur.'),
              ]),
            ],
          ),
        ),
        if (_form.error case final error?)
          Padding(
            padding: const EdgeInsets.all(6),
            child: Text(error, style: const TextStyle(color: AppColors.error)),
          ),
        if (data.editable && !data.task.paused)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _editable ? _form.save : null,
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
                        _editable &&
                            (widget.repository is ReportRepository ||
                                _form.items.isNotEmpty)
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
      ],
    );
  }

  Widget _check(MaintenanceItem item) {
    final check = _form.checks[item.id];
    final result = check?['result'];
    final stored = (_form.data!.draft['checks'] as List)
        .cast<Map<String, dynamic>>();
    final mustResolve = stored.any(
      (value) =>
          value['itemId'] == item.id &&
          value['result'] == 'FAILED' &&
          (value['severity'] == 'CRITICAL' || value['blocksSafeUse'] == true) &&
          !FaultServiceProvider.resolved(value),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(item.title, style: Theme.of(context).textTheme.titleSmall),
          if (item.description case final description?) Text(description),
          Text(
            [
              if (item.required) 'Zorunlu',
              switch (item.safetyControl) {
                true => 'Güvenlik kontrolü',
                false => 'Güvenlik kontrolü değil',
                null => 'Güvenlik sınıflandırması bekliyor',
              },
            ].join(' · '),
          ),
          _choice(
            'Kontrol sonucu',
            'result',
            _results,
            item: item,
            allowed: {
              'FAILED',
              if (!mustResolve) ...[
                'PASSED',
                'NOT_PERFORMED',
                if (item.allowsNotApplicable) 'NOT_APPLICABLE',
              ],
            },
            hint: 'Henüz değerlendirilmedi',
          ),
          if (result != null && result != 'PASSED')
            _field(
              'Kontrol açıklaması veya gerekçe',
              'explanation',
              item: item,
            ),
          if (result == 'FAILED') ...[
            _choice('Bulgu seviyesi', 'severity', _severities, item: item),
            _choice('Müdahale durumu', 'intervention', const {
              'RESOLVED': 'Giderildi',
              'TEMPORARY': 'Geçici müdahale',
              'REQUIRED': 'Ek müdahale gerekli',
            }, item: item),
            _choice(
              'Güvenli kullanımı engelliyor mu?',
              'blocksSafeUse',
              const {'true': 'Evet', 'false': 'Hayır'},
              item: item,
              boolean: true,
            ),
            if (check?['intervention'] == 'RESOLVED') ...[
              _field('Giderilme açıklaması', 'remediation', item: item),
              CheckboxListTile(
                title: const Text(
                  'Gerekli yeniden kontroller gerçekleştirildi',
                ),
                value: check?['retested'] == true,
                onChanged: !_editable
                    ? null
                    : (value) => _form.changeCheck(
                        item.id,
                        'retested',
                        value ?? false,
                      ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _field(
    String label,
    String name, {
    MaintenanceItem? item,
    int max = 1000,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextFormField(
      key: ValueKey((
        name,
        item?.id,
        item == null ? null : _form.checks[item.id]?['result'],
      )),
      initialValue:
          (item == null ? _form.fields[name] : _form.checks[item.id]?[name])
              as String?,
      enabled: _editable,
      minLines: max == 1000 ? 2 : 1,
      maxLines: max == 1000 ? 4 : 1,
      maxLength: max,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onChanged: (value) => item == null
          ? _form.change(name, value)
          : _form.changeCheck(item.id, name, value),
    ),
  );

  Widget _choice(
    String label,
    String name,
    Map<String, String> options, {
    MaintenanceItem? item,
    Set<String>? allowed,
    bool boolean = false,
    String hint = 'Seçiniz',
  }) {
    final raw = item == null
        ? _form.fields[name]
        : _form.checks[item.id]?[name];
    final selected = raw?.toString();
    return Padding(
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
            value: options.containsKey(selected) ? selected : null,
            hint: Text(hint),
            items: [
              for (final option in options.entries)
                DropdownMenuItem(
                  value: option.key,
                  enabled: allowed?.contains(option.key) ?? true,
                  child: Text(option.value, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: !_editable
                ? null
                : (value) {
                    if (value == null) return;
                    final selected = boolean ? value == 'true' : value;
                    if (item == null) {
                      _form.change(name, selected);
                    } else {
                      _form.changeCheck(item.id, name, selected);
                    }
                  },
          ),
        ),
      ),
    );
  }

  Future<void> _date() async {
    final date = await showDatePicker(
      context: context,
      initialDate:
          DateTime.tryParse(_form.fields['followUpDate'] as String? ?? '') ??
          DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2199),
      cancelText: 'Vazgeç',
      confirmText: 'Seç',
      helpText: 'Önerilen müdahale tarihi',
    );
    if (mounted && date != null) {
      _form.change('followUpDate', taskDateParameter(date));
    }
  }
}
