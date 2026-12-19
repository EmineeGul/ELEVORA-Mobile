import 'service_report.dart';

const authorities = [
  'Bina Yöneticisi',
  'Site Yöneticisi',
  'Apartman Görevlisi',
  'Firma Yetkilisi',
  'Müşteri Temsilcisi',
  'Yetkili Diğer Kişi',
];
const reasons = [
  'Müşteri adreste bulunamadı',
  'Bina yetkilisine ulaşılamadı',
  'Müşteri imza vermeyi reddetti',
  'Teknik nedenlerle imza alınamadı',
  'Diğer',
];

class Delivery {
  Delivery(this.raw);
  final ReportMap raw;
  bool get signed => raw['status'] == 'SIGNED';
  bool get ready => raw['ready'] == true;
  bool get changed => raw['changed'] == true;
  String get label => switch (raw['status']) {
    'SIGNED' => 'İmzalı teslim',
    'UNSIGNED' => 'İmzasız girişim • Teslim onaylanmadı',
    'INVALID' => 'Rapor değişti. Yeniden imza alın.',
    'DRAFT' => 'Teslim taslağı',
    _ => 'Teslim bekleniyor',
  };
  ReportMap get checks => raw['checks'] ?? {};
  Map<String, Object> get fields => {
    for (final e in (raw['fields'] as Map? ?? {}).entries)
      if (e.value != null) e.key as String: e.value as Object,
  };
}
