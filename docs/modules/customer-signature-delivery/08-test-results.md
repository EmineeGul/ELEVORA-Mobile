# İzole doğrulama sonuçları

19 Aralık 2026 tarihinde son backend ve Flutter değişiklikleri üzerinde çalıştırıldı.

| Komut | Sonuç |
| --- | --- |
| mvn verify | 54 başarılı, 0 hata, 0 başarısız, 0 atlanan |
| flutter analyze | Sorun bulunmadı |
| flutter test | 89 başarılı |
| Toplam | 143 başarılı otomatik test |

PostgreSQL 17 üzerinde boş elevora_auth_test için AUTH_TEST_DB_URL ve ayrı boş elevora_delivery_upgrade_test için DELIVERY_UPGRADE_DB_URL tanımlandı. İki bağlantı aynı geçici sunucuda AUTH_TEST_DB_USER kullanır. Testler yalnızca izole kümelerde çalıştırılmalıdır. DeliveryMigrationTests ikinci adres verilmediğinde çalışmaz. V8 ara durumu için her çalıştırmada boş veritabanı gerekir.

## PDD-019 §34 kapsamı

- AuthenticationIntegrationTests.deliveryValidatesSignatureAccessAndReportHistory senaryo 1–19, 21–23 ve 26–28 için taslak sürümü, alanlar, bozuk CRC, tek nokta, küçük çizim, boyut, ikinci görevde tekrar, yetkisiz görüntüleme, eşzamanlı rapor kaydı, aynı içerik ve revizyon kontrollerini içerir. Transaction geri alındığında ve commit öncesi dosya bozulduğunda satır ve dosya kalmadığı kontrol edildi.
- workflowLocksSnapshotsAndPreservesWorkingTime imzasız akışı, 17–18 ve 20–23 kapsamındaki kilitleri, iki istekte 200/409 sonucunu, bildirim hatasında geri almayı, sayaç ve revizyonu sınar. Yöneticiye UNSIGNED gider. Teslim tarihi ve beyan yoktur.
- Yönetici saha işlemi testi 24 için öz onayı engeller. DeliveryMigrationTests 25 için tamamlanmış sentetik V8 görevini, süreyi ve tablo kimliğini denetler. Mevcut gerçek müşteri verileri kullanılmadı.
- Flyway V1–V10 ve V8 üzerine V9–V10 başarılı. Yeniden migrate sıfır işlem yaptı. [Katalog bulguları](../../database/12-migration-validation.md).

## Flutter ve regresyon

service_report_test.dart görev ve rapor gösterimi, sekmeler, 320 × 640 ekran, 360 piksel klavye, çizim, PNG üretimi, kaydırma, temizleme, yetki ve beyan, kayıt gövdesi, taslak uyarısı, güvenli çıkış, imzasız gerekçe, çakışma ve gönderim sonuçlarını sınar. Widget testleri sahte repository kullanır. API doğrulamaları MockMvc ile gerçek PostgreSQL üzerinde yapılır.

Tam paketlere oturum, görevler, bakım, arıza, ekler, malzemeler, Türkçe metinler, rapor ve iş akışı regresyonları dahildir. Cihaz üzerinde uçtan uca çalışma ve yerel migration yapılmadı.
