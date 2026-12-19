import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/service_report.dart';
import '../providers/attachment_provider.dart';
import '../repositories/task_detail_repository.dart';
import 'attachment_preview.dart';
import 'dashboard_task_cards.dart';
import 'task_operation_widgets.dart';
import 'task_presentation.dart';

String reportDate(Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  return date == null ? 'Kayıt yok' : formatTaskDate(date.toLocal());
}

String _duration(int value) =>
    Duration(milliseconds: value).toString().split('.').first;

class ReportSteps extends StatelessWidget {
  const ReportSteps(
    this.r, {
    super.key,
    this.signed = false,
    this.delivery = false,
  });
  final bool signed, delivery;
  final ServiceReport r;
  @override
  Widget build(BuildContext context) {
    final stages = {
      'İşlem': r.historical || (r.readiness.isNotEmpty && r.errors.isEmpty),
      'Rapor': r.historical && r.draft.isNotEmpty || r.ready,
      'İmza': signed || r.content['deliveryStatus'] == 'SIGNED',
      'Onay': r.detail.item.approval == 'YEREL_ONAY',
    };
    return ReportProgress(stages, delivery: delivery);
  }
}

class ReportProgress extends StatelessWidget {
  const ReportProgress(this.stages, {super.key, this.delivery = false});
  final Map<String, bool> stages;
  final bool delivery;
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            for (final e in stages.entries)
              Expanded(
                child: Column(
                  children: [
                    Icon(
                      e.value
                          ? Icons.check_circle
                          : delivery && e.key == 'İmza'
                          ? Icons.draw
                          : !delivery && e.key == 'Rapor'
                          ? Icons.description
                          : Icons.radio_button_unchecked,
                      color: e.value
                          ? AppColors.success
                          : e.key == (delivery ? 'İmza' : 'Rapor')
                          ? AppColors.navy
                          : AppColors.muted,
                    ),
                    Text(e.key, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

const _labels = {
  'SUITABLE': 'Uygun',
  'NONCONFORMING': 'Uygunsuz',
  'NOT_APPLICABLE': 'Uygulanamaz',
  'PASSED': 'Başarılı',
  'FAILED': 'Başarısız',
  'NOT_PERFORMED': 'Gerçekleştirilemedi',
  'LOW': 'Düşük',
  'MEDIUM': 'Orta',
  'HIGH': 'Yüksek',
  'CRITICAL': 'Kritik',
  'RESOLVED': 'Giderildi',
  'REQUIRED': 'Ek müdahale gerekli',
  'TEMPORARY': 'Geçici müdahale',
  'FIXED': 'Arıza giderildi',
  'UNRESOLVED': 'Arıza giderilemedi',
  'FURTHER_INSPECTION': 'İleri inceleme gerekli',
  'SERVICE_COMPLETED': 'Servis kontrolü tamamlandı',
  'CONFIRMED': 'Kesin teşhis',
  'PRELIMINARY': 'Ön teşhis',
  'UNKNOWN': 'Belirsiz',
  'PART': 'Parça',
  'SPECIALIST': 'Uzman',
  'INSPECTION': 'İnceleme',
  'MANUFACTURER': 'Üretici',
  'SAFETY_REVIEW': 'Güvenlik incelemesi',
  'OTHER': 'Diğer',
  'ELECTRICAL': 'Elektrik',
  'MECHANICAL': 'Mekanik',
  'DOORS': 'Kapılar',
  'SENSORS': 'Sensörler',
  'REPLACEMENT': 'Parça değişimi',
  'ADJUSTMENTS': 'Ayarlar',
  'CLEANING': 'Temizlik',
  'TESTS': 'Testler',
  'LUBRICATION': 'Yağlama',
  'SAFETY': 'Güvenlik',
  'FUNCTIONAL_TESTS': 'Fonksiyon testleri',
  'WORKING': 'Çalışıyor',
  'IRREGULAR': 'Düzensiz çalışıyor',
  'STOPPED': 'Durmuş',
  'OUT_OF_SERVICE': 'Kullanım dışı',
  'PRESENT': 'Mahsur kalan var',
  'NONE': 'Mahsur kalan yok',
  'UNVERIFIED': 'Doğrulanmadı',
  'DOOR': 'Kapı',
  'PANEL': 'Pano',
  'MOTOR_DRIVE': 'Motor ve sürücü',
  'SENSOR': 'Sensör',
  'COMMUNICATION': 'Haberleşme',
  ...taskPriorities,
};

class ReportSections extends StatelessWidget {
  const ReportSections(
    this.r, {
    super.key,
    this.technical,
    this.materials,
    this.files,
    this.resources,
    this.preview = false,
  });
  final ServiceReport r;
  final TaskResources? resources;
  final VoidCallback? technical, materials, files;
  final bool preview;

  Widget _fold(String title, List<Widget> children, {bool open = false}) =>
      Card(
        color: Colors.white,
        child: ExpansionTile(
          initiallyExpanded: open || preview,
          shape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: children.isEmpty
              ? [const Text('Kayıt bulunmuyor.')]
              : children,
        ),
      );
  Widget _line(String label, Object? value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: AppColors.muted)),
        ),
        Expanded(
          child: value is Widget
              ? Align(alignment: Alignment.centerRight, child: value)
              : Text(
                  value?.toString() ?? 'Belirtilmedi',
                  textAlign: TextAlign.end,
                ),
        ),
      ],
    ),
  );
  Widget _stat(String label, IconData icon, String value, {Widget? live}) =>
      Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Icon(icon, color: AppColors.teal, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    live ??
                        Text(
                          value,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: AppColors.navy,
                          ),
                        ),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  Widget _pair(Widget a, Widget b) => Row(
    children: [
      Expanded(child: a),
      Expanded(child: b),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final detail = r.detail, task = detail.item.task, d = r.technical;
    final filesList = r.rows('attachments'), rows = r.rows('materials');
    final repo = resources?.attachments(task.id);
    final pdf = filesList.where(document).length;
    final elapsed = r.content['milliseconds'] as int? ?? detail.milliseconds;
    Widget? liveTime() =>
        detail.running && !preview && detail.planning.startedAt != null
        ? TaskElapsedTime(
            startedAt: detail.planning.startedAt!,
            milliseconds: elapsed,
            running: true,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
              fontSize: 15,
            ),
          )
        : null;
    final answers = {for (final c in r.checks) c['itemId']: c};
    final counts = <String, int>{
      if (task.type == 'bakim') ...{
        'SUITABLE': 0,
        'NONCONFORMING': 0,
      } else ...{
        'PASSED': 0,
        'FAILED': 0,
        'NOT_PERFORMED': 0,
      },
      'NOT_APPLICABLE': 0,
    };
    for (final c in r.checks) {
      counts.update(c['result'], (v) => v + 1, ifAbsent: () => 1);
    }
    final issue = r.issues.any(
      (c) =>
          c['severity'] == 'CRITICAL' &&
          (c['intervention'] != 'RESOLVED' || c['retested'] != true),
    );
    final labels = {
      ...maintenanceCategories,
      ...interventionCategories,
      ...documentCategories,
      'GENEL': 'Genel',
    };
    final canEdit = r.editable && !preview;
    final technicalButton = TextButton(
      onPressed: technical,
      child: Text(canEdit ? 'Teknik İşlemi Düzenle' : 'Teknik İşlemi Gör'),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _pair(
          _stat(
            'Çalışma Süresi',
            Icons.timer_outlined,
            _duration(elapsed),
            live: liveTime(),
          ),
          _stat(
            'Kontrol Maddeleri',
            Icons.fact_check_outlined,
            '${r.checks.length}/${r.items.length}',
          ),
        ),
        _pair(
          _stat(
            'Malzeme Kullanımı',
            Icons.inventory_2_outlined,
            '${r.uses.length} kayıt',
          ),
          _stat('Ekli Dosyalar', Icons.attachment, '${filesList.length}'),
        ),
        TaskOperationCard('Çalışma Zamanı', [
          _line('Başlangıç', reportDate(detail.planning.startedAt)),
          const Text('Aktif çalışma süresi'),
          if (detail.planning.startedAt != null)
            TaskElapsedTime(
              startedAt: detail.planning.startedAt!,
              milliseconds: elapsed,
              running: detail.running && !preview,
            ),
          _line('Toplam mola', _duration(r.raw['breakMilliseconds'] ?? 0)),
          _line('Teknik işlem bitişi', reportDate(detail.item.completedAt)),
          _line('Toplam çalışma', liveTime() ?? _duration(elapsed)),
          if (r.historical)
            _line('Onaya gönderim', reportDate(r.raw['submittedAt'])),
        ]),
        _fold('Müşteri ve Asansör Bilgileri', [
          _line('Müşteri', task.customerId),
          _line('Bina / konum', null),
          _line('Asansör', task.elevatorId),
          _line('Görev tarihi', reportDate(task.scheduled)),
          _line('Teknisyen', r.content['technician'] ?? detail.technician),
        ]),
        _fold('Kontrol Listesi Özeti', [
          _line('Toplam', r.items.length),
          _line('Cevaplanan', r.checks.length),
          for (final c in counts.entries)
            _line(_labels[c.key] ?? 'Diğer', c.value),
          _line(
            'Bekleyen',
            r.items.where((i) => !answers.containsKey(i['id'])).length,
          ),
          if (!preview)
            TextButton(
              onPressed: technical,
              child: Text(
                canEdit
                    ? 'Tüm Kontrol Maddelerini Gör ve Düzenle'
                    : 'Tüm Kontrol Maddelerini Gör',
              ),
            ),
        ], open: true),
        _fold('Arıza ve Uygunsuzluklar', [
          if (issue)
            const Text(
              'Çözülmemiş kritik uygunsuzluk',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          if (r.content['report']?['description'] != null)
            Text(r.content['report']['description']),
          if (r.content['report']?['reportedAt'] != null)
            _line(
              'Bildirim zamanı',
              reportDate(r.content['report']['reportedAt']),
            ),
          for (final e in const {
            'initialState': 'İlk durum',
            'entrapment': 'Kurtarma',
            'category': 'Kategori',
            'diagnosis': 'Teşhis',
            'severity': 'Önem',
            'outcome': 'Sonuç',
          }.entries)
            if (d[e.key] != null) _line(e.value, _labels[d[e.key]]),
          for (final e in const {
            'component': 'Bileşen',
            'faultCode': 'Arıza kodu',
            'inspection': 'İnceleme',
            'serviceEvaluation': 'Servis değerlendirmesi',
            'diagnosisNotes': 'Teşhis notu',
            'resolution': 'Çözüm',
          }.entries)
            if (d[e.key] != null) _line(e.value, d[e.key]),
          if (r.issues.isEmpty)
            const Text('Kontrollerde kayıtlı uygunsuzluk yok.'),
          for (final c in r.issues) ...[
            const Divider(),
            Text(r.title(c['itemId'])),
            _line('Önem', _labels[c['severity']]),
            _line('Müdahale', _labels[c['intervention']]),
            if (c['retested'] != null)
              _line('Son doğrulama', c['retested'] ? 'Evet' : 'Hayır'),
            Text(c['explanation'] ?? ''),
            if (c['blocksSafeUse'] == true)
              const Text(
                'Güvenli kullanıma engel',
                style: TextStyle(color: AppColors.error),
              ),
          ],
        ], open: issue || task.type != 'bakim'),
        _fold('Gerçekleştirilen İşlemler', [
          for (final o in d['operations'] ?? [])
            Text('• ${_labels[o] ?? 'Diğer'}'),
          for (final k in ['otherOperations', 'interventionNotes', 'notes'])
            if (d[k] != null) Text(d[k]),
          for (final e in r.timeline) _line(reportDate(e.at), e.label),
        ], open: true),
        _fold('Malzeme ve Parça Özeti', [
          if (r.content['quantitiesByUnit'] case final Map totals)
            for (final total in totals.entries)
              _line('Toplam kullanım', '${total.value} ${total.key}'),
          if (rows.isEmpty) const Text('Aktif malzeme kaydı yok.'),
          for (final m in rows) ...[
            Text(
              '${m['code'] ?? ''} ${m['name']}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            _line(
              const {
                    'USE': 'Kullanım',
                    'PART': 'Parça değişimi',
                    'NEED': 'Ek ihtiyaç',
                  }[m['kind']] ??
                  'Malzeme',
              '${m['quantity']} ${m['unit']}',
            ),
            if (m['part'] case final Map part) ...[
              _line('Eski parça', part['oldName']),
              _line('Eski seri', part['oldSerial']),
              _line('Yeni seri', part['serials']?.join(', ')),
            ],
            if (m['reason'] != null) Text(m['reason']),
            if (m['description'] != null) Text(m['description']),
            const Divider(),
          ],
          if (materials != null)
            TextButton(
              onPressed: materials,
              child: const Text('Malzeme ve Parçaları Düzenle'),
            ),
        ], open: true),
        _fold('Fotoğraf ve Belge Özeti', [
          for (final id in r.content['evidenceItems'] ?? [])
            if (!filesList.any((f) => !document(f) && f['itemId'] == id))
              Text(
                'Fotoğraf gerekli · ${r.title(id)}',
                style: const TextStyle(color: AppColors.warning),
              ),
          Text('${filesList.length - pdf} fotoğraf • $pdf belge'),
          for (final (index, f) in filesList.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: repo == null || document(f)
                  ? const Icon(Icons.description_outlined)
                  : SizedBox.square(
                      dimension: 48,
                      child: FileImageView(
                        repo,
                        f['id'],
                        key: ValueKey(f['id']),
                      ),
                    ),
              title: Text(f['name']),
              subtitle: Text(
                "${labels[f['category']] ?? 'Diğer'} • ${f['size']} bayt ${f['itemId'] == null ? '' : r.title(f['itemId'])}",
              ),
              onTap: repo == null
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            AttachmentViewer(repo, filesList, index, labels),
                      ),
                    ),
            ),
          if (files != null)
            TextButton(
              onPressed: files,
              child: const Text('Fotoğraf ve Belgeleri Düzenle'),
            ),
        ], open: true),
        TaskOperationCard('Asansörün Son Teknik Durumu', [
          for (final status in [
            'Kullanıma Uygun',
            'Ek Müdahale Gerekiyor',
            'Kullanım Dışı',
            'Değerlendirme Bekliyor',
          ])
            if (!preview || r.content['assessment'] == status)
              Row(
                children: [
                  Icon(
                    r.content['assessment'] == status
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: r.content['assessment'] == status
                        ? AppColors.teal
                        : AppColors.muted,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(status)),
                ],
              ),
          if (r.content['assessment'] == null)
            const Text('Henüz değerlendirme kaydı yok.'),
          if ([
            'TEMPORARY',
            'UNRESOLVED',
            'FURTHER_INSPECTION',
          ].contains(d['outcome']))
            const Text(
              'Ek müdahale gerekiyor',
              style: TextStyle(color: AppColors.warning),
            ),
          if (!preview) technicalButton,
        ]),
        _fold('Son Kontrol ve Test Sonuçları', [
          for (final item in r.items) ...[
            _line(
              item['title'],
              _labels[answers[item['id']]?['result']] ?? 'Bekliyor',
            ),
            if (answers[item['id']] case final Map answer) ...[
              if (answer['explanation'] != null) Text(answer['explanation']),
              if (answer['resolution'] ?? answer['remediation']
                  case final String note)
                Text(note),
              if (answer['retested'] != null)
                _line(
                  'Müdahale sonrası doğrulama',
                  answer['retested'] ? 'Evet' : 'Hayır',
                ),
            ],
          ],
        ]),
        _fold('Takip İşlemi Gereksinimi', [
          _line(
            'Takip',
            d['followUp'] == null
                ? 'Değerlendirme bekliyor'
                : d['followUp']
                ? 'Evet'
                : 'Hayır',
          ),
          if (d['followUp'] == true) ...[
            _line('Neden', _labels[d['followUpReason']] ?? d['followUpNotes']),
            _line('Öncelik', _labels[d['followUpPriority']]),
            _line('Önerilen ziyaret', d['followUpDate']),
            for (final m in rows.where((m) => m['kind'] == 'NEED'))
              _line('İhtiyaç', m['name']),
            if (d['followUpNotes'] != null) Text(d['followUpNotes']),
          ],
          if (canEdit) technicalButton,
        ], open: d['followUp'] == true),
      ],
    );
  }
}
