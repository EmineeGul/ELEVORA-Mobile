# PDD-009 — Test sonuçları

13 Aralık 2026 tarihinde `mvn test` ile **23 backend testi** geçti. Son koşu 18 PostgreSQL entegrasyon testi, dört birim testi ve bir Spring bootstrap testi içerdi. Başarısız veya atlanan test olmadı. Entegrasyon için geçici yerel `elevora_auth_test` veritabanında Flyway ve fixture'lar çalıştırıldı. CRM ayarları boştu.

`flutter test --no-pub` ile **34 birim ve widget testi** geçti. `flutter analyze --no-pub` sorun bildirmedi.

| PDD-009 senaryoları | Otomatik doğrulama |
| --- | --- |
| 1–8, 11–20 | Kişi ve şirket kapsamı, oturum ve rol, pasif kullanıcı ve şirket, görev numarası ve Türkçe arama, boş arama ve görev durumları. Tür ve öncelik birleşik sorguda doğrulandı. |
| 9–10, 21–23 | Müşteri ve asansör numarasıyla arama, yetkili müşteri seçenekleri, müşteri ve özel tarih filtreleri. Müşteri adı mevcut şemada bulunmuyor. |
| 24–33 | Hatalı parametreler, öncelik ve planlanan tarih sırası, ikinci sayfa, boyut sınırı, toplamlar ve durum sayaçları. Sayfa birleştirmede mükerrer kimlikler Flutter testinde elendi. Gerçek atanma tarihi şemada bulunmadığından senaryo 27 uygulanamadı. |
| 34–39 | Gerçek maddelerden ilerleme, maddesiz görev, teslim tarihi ve onay bekleme istisnası, onay ve tamamlanma ayrımı. Ana sayfa Bekleyen grubuyla filtreli geçiş hem API hem widget testinde kapsandı. |
| 40–49, 51, 53 | Etkin sekme, panel, uygulama ve temizleme, taslak iptali, 350 ms debounce, yanıt sırası, boş liste, hata, tekrar deneme ve sonraki sayfa hatası. Navigasyon 320 × 640 ve 390 × 844 mantıksal pikselde çalıştırıldı. |
| 50, 52, 54–55 | Mevcut yenileme, çıkış, giriş ve ana sayfa regresyonları geçti. Görev uçları CRM bağlantısı kapalı test bağlamında çalıştı. Görev listesinde gerçek cihaz hareketiyle yenileme ve farklı kullanıcıyla yeniden giriş manuel listede. |

Müşteri adı, adres, konum ve atanma tarihi kaynaklı durumlar mevcut veri modeliyle doğrulanamaz. Cihaz üzerinde Stitch karşılaştırması, işletim sistemi klavyesi, fiziksel ekran, kaydırma ve gerçek kullanıcı kabulü bekliyor. Emülatör entegrasyon testleri çalıştırılmadı. [Manuel kontrol listesi](07-task-list-manual-verification-checklist.md)

Geçici PostgreSQL kümeleri durduruldu ve kaldırıldı. Maven ve Java test süreçleri sona erdi. HTTP backend başlatılmadı. Son port denetiminde 8082 üzerinde dinleyici görülmedi.
