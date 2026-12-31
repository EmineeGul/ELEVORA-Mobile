# PDD-031.2.8 doğrulama raporu

24 Aralık 2026 · Genel sonuç **PARTIAL**. Kapanış açık.

| Kontrol | Sonuç | Kanıt ve sınır |
|---|---|---|
| V32 → V33 → V34 sırası ve mevcut kuyruk kayıtları | PASS | İki bağımsız PostgreSQL 17 kümesinde SQL dosyaları JDBC ile uygulandı. V32 sonrası eklenen FAILED, PENDING ve SENT kayıtlarının durumları ve örnek JSON değeri korundu. V33 mevcut satırlara 0 değerli deneme sayacı ekledi. |
| Tam CRM şeması ve Flyway yükseltmesi | PARTIAL | V1 başlangıç şeması migration dizininde yok. Temsili görev tabloları ve V28 kullanıldı. Tam V31 kopyası veya Flyway geçmişiyle sınanmadı. |
| CRM backend ve mobil backend | PASS | İki projede de mvn.cmd -o compile başarılı. |
| CRM frontend | PASS | npm.cmd run build geçici çıktı dizininde başarılı. Vite 500 kB üzerinde paket uyarısı verdi. |
| Flutter analyze --no-pub | FAIL | 3 info, hata veya uyarı yok. customer_detail_provider.dart 46, notification_provider.dart 95 ve field_personnel_screen.dart 111. Kapsam dışı stil bulguları değiştirilmedi. |
| CRM birim testleri | PASS | BakimServiceTest 9/9. Yeni JdbcClient bağımlılığı ve bağlı aktif mobil görevi olmayan test senaryosu için sorgu taklidi eklendi. |
| Mobil birim testleri | PASS | TaskServiceTests, MaintenanceRulesTests, ReportPdfTests toplam 8/8. TaskServiceTests kurucusuna eksik Optional.empty() eklendi. |
| Atama, düzenleme, iptal, yeniden atama, onay, revizyon | PARTIAL | Altı tür gerçek CRM Outbox servisinden yerel HTTP taklidine gönderildi. Altı istek ve altı SENT doğrulandı. Görev oluşturma ve mobil veri değişiklikleri uçtan uca çalıştırılmadı. |
| Commit, rollback, bağlantı kesintisi | PASS | Spring olayı commit öncesinde gönderilmedi. Rollback kaydı silindi. Kapalı uç nokta ilk denemede FAILED üretti. |
| Otomatik retry ve yeniden başlatma | PASS | İlk JVM kapandıktan sonra ikinci JVM aynı izole veritabanında Spring zamanlayıcısıyla ikinci denemeyi tamamladı. |
| Altı deneme sınırı | PASS | Hemen yeniden gönderim olmadı. Bekleme süreleri test verisinin zaman damgasıyla hızlandırıldı. Altıncı başarısızlıktan sonra otomatik deneme durdu. |
| Tüm artan bekleme aralıklarının gerçek süresi | NOT TESTED | Tüm süreler duvar saatiyle ölçülmedi. |
| Manuel retry, çakışma ve mükerrer kayıt | PASS | Altı denemeden sonra yetkili yönetici başarılı oldu. Eş zamanlı, eski sayaçlı ve SENT istekleri engellendi. Tekrarlanan atama ikinci kayıt üretmedi. |
| Olay sıralaması ve sürüm | PASS | Aynı sürümde önceki başarısız olay sonraki olayı engelledi. Eski sürüm aktarılmadı. |
| Organizasyon ve yönetici sınırı | PASS | Başka organizasyonla retry reddedildi. Yönetici olmayan çağrı 403 verdi. Kimlik bağlamı testte taklit edildi. |
| Mobil Aktarımlar ve API | PARTIAL | Gerçek GorevController detay ve retry yanıtları JSON olarak incelendi. Alanlar JSX ile karşılaştırıldı. Beş durum servis düzeyinde gözlendi. |
| Tarayıcı, gerçek mobil alıcı ve bakımın tek kez tamamlanması | NOT TESTED | Gerçek oturumla ekran, mobil rapor ve eklerin korunması, bakımın mükerrer tamamlanmaması ve altı akışın iki sistemdeki son durumları ayrıca doğrulanmalı. |
| Temizlik | PASS | Geçici kümeler, HTTP taklidi ve JVM süreçleri sonlandı. Test verileri ve geçici çıktı dizini kaldırıldı. 8082 ve 55438 üzerinde dinleyici yok. Ana veritabanı kullanılmadı. |
