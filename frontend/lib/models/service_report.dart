import 'task_detail.dart';

typedef ReportMap = Map<String, dynamic>;

class ServiceReport {
  ServiceReport(this.raw) : detail = _detail(raw);
  static TaskDetail _detail(ReportMap data) {
    final current = data['detail'] as ReportMap;
    final content = data['content'] as ReportMap;
    if (data['historical'] != true || content['task'] is! ReportMap) {
      return TaskDetail.fromJson(current);
    }
    final task = current['task'] as ReportMap;
    return TaskDetail.fromJson(<String, dynamic>{
      ...current,
      'technician': content['technician'] ?? current['technician'],
      'task': <String, dynamic>{
        ...task,
        ...content['task'] as ReportMap,
        for (final key in ['status', 'approval', 'completedAt', 'overdue'])
          key: task[key],
      },
    });
  }

  final ReportMap raw;
  final TaskDetail detail;
  bool get editable => raw['editable'] == true;
  bool get historical => raw['historical'] == true;
  ReportMap get content => raw['content'] as ReportMap;
  ReportMap get draft => raw['draft'] as ReportMap? ?? {};
  ReportMap get technical => content['draft'] as ReportMap? ?? {};
  ReportMap get readiness => raw['readiness'] as ReportMap? ?? {};
  ReportMap get sections => readiness['sections'] as ReportMap? ?? {};
  List<String> get errors => List<String>.from(readiness['errors'] ?? []);
  List<ReportMap> rows(String key) =>
      (content[key] as List? ?? []).cast<ReportMap>();
  List<ReportMap> get checks =>
      ((technical['answers'] ?? technical['checks'] ?? []) as List)
          .cast<ReportMap>();
  List<({DateTime at, String label})> get timeline {
    final result = <({DateTime at, String label})>[];
    void add(dynamic value, String label) {
      final at = DateTime.tryParse(value?.toString() ?? '');
      if (at != null) result.add((at: at, label: label));
    }

    for (final e in raw['events'] ?? []) {
      final label = const {
        'GOREV_BASLATILDI': 'Görev başlatıldı',
        'ARA_VERILDI': 'Ara verildi',
        'GOREVE_DEVAM_EDILDI': 'Göreve devam edildi',
        'ONAYA_GONDERILDI': 'Onaya gönderildi',
        'REVIZYON_BASLATILDI': 'Revizyon başladı',
        'GOREV_ONAYLANDI': 'Görev onaylandı',
        'DUZELTME_ISTENDI': 'Düzeltme istendi',
      }[e['name']];
      if (label != null) add(e['time'], label);
    }
    for (final m in rows('materials')) {
      add(
        m['created'],
        '${m['kind'] == 'NEED'
            ? 'İhtiyaç'
            : m['kind'] == 'PART'
            ? 'Parça değişimi'
            : 'Malzeme'} kaydı · ${m['name']}',
      );
    }
    for (final f in rows('attachments')) {
      add(f['created'], 'Dosya eklendi · ${f['name']}');
    }
    add(content['savedAt'], 'Teknik form kaydedildi');
    add(draft['savedAt'], 'Rapor kaydedildi');
    return result..sort((a, b) => a.at.compareTo(b.at));
  }

  Iterable<ReportMap> get items =>
      rows('categories').expand((c) => (c['items'] as List).cast<ReportMap>());
  Iterable<ReportMap> get uses =>
      rows('materials').where((m) => m['kind'] != 'NEED');
  Iterable<ReportMap> get issues => checks.where(
    (c) => const ['FAILED', 'NONCONFORMING'].contains(c['result']),
  );
  String title(Object? id) =>
      items.where((i) => i['id'] == id).firstOrNull?['title'] ??
      'Kontrol maddesi';
  bool get ready =>
      readiness['percent'] == 100 && draft['declaredAt'] != null && editable;
  Map<String, Object> get submission => {
    'version': content['formVersion'],
    'reportVersion': draft['version'],
    'lockVersion': draft['lockVersion'],
    'contentHash': draft['contentHash'],
  };
}
