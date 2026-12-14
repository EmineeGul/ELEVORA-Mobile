# Bakım İşlemi mimarisi

Flutter ekranı ve ortak navigasyon kabuğu, bakım provider'ı üzerinden repository çağırır. Repository mevcut JWT yenileme ve HTTP istemcisini kullanır. Zaman göstergesi backend başlangıç anı ve cihaz saatiyle çalışır. Timer ekran kapatılınca temizlenir.

Backend katmanında MaintenanceController, MaintenanceService ve MaintenanceRepository görev kapsamını doğrular ve bakım verisini taşır. Mevcut TaskService görev özeti ve durum kuralları için yeniden kullanılır. Yazma işlemleri görev satırı kilidi ve taslak sürümüyle yürütülür. Bakım formu, cevaplar ve geçmiş aynı transaction içinde güncellenir.

Atama, görev türü, görev durumu ve organizasyon her işlemde doğrulanır. Son form dondurulmuşsa veya görev düzenlenebilir durumdan çıktıysa mevcut okuma yetkisi kapsamındaki kayıt salt okunurdur. Onay, düzeltme revizyonu üretimi ve gönderim işlemleri sonraki akışlara aittir.

- [API sözleşmesi](04-maintenance-api-contract.md)
- [Mobil navigasyon](../../architecture/03-mobile-navigation-architecture.md)
