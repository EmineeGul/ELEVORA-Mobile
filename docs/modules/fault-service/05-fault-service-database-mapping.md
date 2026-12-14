# Arıza ve Servis veritabanı eşlemesi

| Tablo | V5 kullanımı |
| --- | --- |
| gorevler | Yerel görev PK ile tanımlanır. `crm_gorev_id` boş olabilir. CRM kimliği olan kayıtların şirket kapsamlı UNIQUE kuralı korunur. |
| ariza_mudahale_formlari | `crm_destek_id` boş olabilir. `mobil_taslak` form verisini, `taslak_kilit_surumu` eşzamanlı yazma sürümünü saklar. Mevcut form revizyonu ve tipli ilişkiler korunur. |
| kontrol_listesi_maddeleri | `guvenlik_kontrolu` değerleri true, false ve NULL olarak güvenlik, güvenlik dışı ve sınıflandırılmamış durumları temsil eder. |
| kontrol_listesi_cevaplari | Mevcut JSON skaler cevap ve ayrıntı sütunları son kontrolü taşır. |
| gorev_islem_gecmisi | Önceki kontrol sonucu `SERVIS_KONTROL_GECMISI` olayı olarak saklanır. |
| saha_fotograflari ve kullanilan_malzemeler | Göreve bağlı salt okunur özetler. |

İlk form için görev satırı kilitlenir. Görev, form, cevap ve kontrol maddeleri organizasyon kapsamı içinde kalır. V1–V4 dosyaları değiştirilmedi. Örnek görevler Flyway dışındaki yerel betikle hazırlanır.

- [Migration](../../../backend/src/main/resources/db/migration/V5__fault_service_operation.sql)
- [Veri sözlüğü](../../database/03-data-dictionary.md)
- [ERD](../../database/05-database-erd.md)
