# PDD-010 — Test sonuçları

13 Aralık 2026 tarihli son koşuda **27 backend testi** geçti. Bunların 21'i geçici ve izole PostgreSQL entegrasyon testi, beşi birim testi ve biri bootstrap testidir. Başarısız veya atlanan test yoktur. Entegrasyon testleri CRM istemcisi kapalıyken çalıştı.

**41 Flutter birim ve widget testi** geçti. `flutter analyze --no-pub` sorun bildirmedi.

| Kapsam | Kanıt |
| --- | --- |
| Yetki ve detay | Atanan personelin görevi, şirket ve personel izolasyonu, bulunmayan görev, oturumsuz erişim ve yönetici reddi. Mevcut oturum ve pasif kullanıcı/şirket testleri de geçti. |
| Gerçek veri ve geçmiş | Açıklamanın tamamı, şirket saat dilimi, mevcut müşteri ve asansör referansları, sayfalı geçmiş, gerçek iade açıklaması, yetkili saha fotoğrafı metaverisi, liste-detay ilerleme tutarlılığı ve salt okunur sorgu. |
| Başlatma | Sunucu başlangıç zamanı, tek geçmiş kaydı, durum sunumu, geçersiz durum ve gövde reddi, atama kapsamı, aynı anda iki istek, başarısız geçmiş kaydında geri alma ve farklı aktif görev varken izinli başlatma. |
| Flutter | Onay penceresi, Vazgeç, çift basmanın engellenmesi, ağ hatası sonrası güvenli durum sorgusu, dinamik CTA, dar ekran, ana sayfadan başlatma, listeden detay ve filtreli geri dönüş. |
| Regresyon | Oturum yenileme, soğuk başlangıçta giriş, arka plandan dönüş, çıkış, kullanıcı değişimi, görev listesi ve ana sayfa. |

Telefon ve adres verisi bulunmadığından gerçek telefon ve harita yönlendirmeleri uygulanabilir değildir. Yönetici notu, referans belge içeriği ve güvenli fotoğraf ön izlemesi de mevcut altyapıyla doğrulanamaz. Emülatör ve fiziksel görünüm denetlenmedi. [Manuel doğrulama](14-task-detail-manual-verification-checklist.md)

Geçici PostgreSQL kümeleri durduruldu ve silindi. Maven ve Java test süreçleri tamamlandı. HTTP backend başlatılmadı. Son kontrolde 8082 portunda dinleyici görülmedi.
