import 'service_report.dart';

const historyLabels = {
  'all': 'Tümü',
  'pending': 'Onay Bekleyen',
  'correction': 'Düzeltme İstenen',
  'completed': 'Tamamlanan',
  'cancelled': 'İptal Edildi',
};
const historyTypes = {
  'bakim': 'Periyodik Bakım',
  'ariza': 'Arıza Müdahalesi',
  'kontrol': 'Servis Kontrolü',
};
const signatureLabels = {
  'SIGNED': 'Müşteri İmzası Alındı',
  'UNSIGNED': 'Müşteri İmzası Alınamadı',
  'INVALID': 'Yeniden İmza Gerekiyor',
  'EMPTY': 'Teslim Kaydı Bekliyor',
};
const historySorts = {
  'newest': 'En yeni işlem',
  'oldest': 'En eski işlem',
  'updated': 'Son güncelleme',
  'priority': 'Önceliğe göre',
};

String decisionLabel(Object? value) => switch (value) {
  'YEREL_ONAY' || 'CRM_ONAY' => 'Yönetici tarafından onaylandı',
  'YEREL_IADE' || 'CRM_IADE' => 'Düzeltme istendi',
  'YEREL_BEKLIYOR' || 'CRM_BEKLIYOR' => 'Yönetici onayı bekleniyor',
  _ => 'Onay kaydı doğrulanamadı',
};

class ApprovalPage {
  ApprovalPage(ReportMap raw)
    : items = (raw['items'] as List).cast<ReportMap>(),
      counts = Map<String, int>.from(raw['counts']),
      total = raw['total'],
      unread = raw['unread'],
      more = raw['hasNext'],
      revision = raw['revision'],
      today = DateTime.parse(raw['companyDate']);
  final List<ReportMap> items;
  final Map<String, int> counts;
  final int total, unread;
  final bool more;
  final String revision;
  final DateTime today;
}

ServiceReport archivedReport(ReportMap response) {
  final c = response['content'] as ReportMap;
  return ServiceReport({
    'historical': true,
    'editable': false,
    'content': <String, dynamic>{...c, 'deliveryStatus': response['signature']},
    'draft': c['serviceReport'],
    'readiness': c['readiness'],
    'submittedAt': response['submitted'],
    'breakMilliseconds': c['breakMilliseconds'],
    'detail': <String, dynamic>{
      'task': <String, dynamic>{
        ...c['task'] as ReportMap,
        'approval': response['decision'],
      },
      'planning': <String, dynamic>{},
      'history': <String, dynamic>{'items': [], 'page': 0, 'hasNext': false},
      'checklist': [],
      'action': 'NONE',
      'unread': 0,
    },
  });
}
