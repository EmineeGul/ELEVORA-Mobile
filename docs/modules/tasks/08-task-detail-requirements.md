# PDD-010 — Görev Detayı gereksinimleri

Saha personeli kendisine atanmış görevi ana sayfa veya Görevlerim üzerinden açar. Detay güncel görev durumunu, önceliği, açıklamayı, teknisyeni, planlama ve çalışma zamanlarını, ilişkili referansları, bakım kontrol listesi ve geçmişi gösterir. İşlem alanı backend izinlerine göre değişir.

| Gereksinim | Kapsam |
| --- | --- |
| FR-015, FR-016, FR-025, FR-027 ve BR-002 | Sadece kişiye atanmış görev, şirket izolasyonu, salt okunur kapalı görev bilgileri |
| FR-018, BR-008, BR-012 | İzinli başlatma geçişi, gerçek başlangıç zamanı ve değiştirilemeyen işlem geçmişi |
| FR-024, FR-029–FR-031, FR-041–FR-042, FR-050 | Görev geçmişi, bakım ilerlemesi, mevcut müşteri ve asansör referansları |
| NFR-003, NFR-005, NFR-009–NFR-016, NFR-020–NFR-021 | Türkçe mobil ekran, REST, yetkilendirme, hata/boş/yükleme, otomatik test ve PDD arşivi |

Bakım veya arıza veri giriş ekranı, kontrol listesi doldurma, yönetici onayı, ek yükleme ve müşteri/asansör yönetimi sonraki kapsamlardır.
