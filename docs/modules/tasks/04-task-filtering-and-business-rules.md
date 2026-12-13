# PDD-009 — Filtreleme ve iş kuralları

| Liste grubu | Durumlar |
| --- | --- |
| Bekleyen | `acik`, `atandi`, `duzeltme_bekliyor` |
| Devam Eden | `devam_ediyor`, `sorun_devam_ediyor` |
| Onay Bekleyen | `onay_bekliyor` |
| Tamamlanan | `tamamlandi`, `kapatildi` |
| Düzeltme Bekliyor | `duzeltme_bekliyor` |
| İptal Edildi | `iptal_edildi` |
| Ana sayfa Bekleyen | Bekleyen grubuna ek olarak `onay_bekliyor` |
| Tümü | İptal edilenler dahil bütün yetkili atamalar |

Arama görev numarası, başlık, açıklama, müşteri ve asansör referanslarında çalışır. Türkçe harfler karşılaştırılır, dış boşluklar temizlenir. Farklı filtre kategorileri AND ile birleşir. Durum grupları birden çok durum değerini OR ile kapsar. Panel ve hızlı filtre aynı durum seçimini kullanır. Hızlı sayaçlar seçili durum dışındaki filtreleri dikkate alır.

Tarih filtresi şirket saatine göre planlanan başlangıca uygulanır. Hafta pazartesi başlar. Özel aralık bitiş gününü kapsar. Varsayılan sıralama aktif kritik, yüksek, orta ve düşük görevleri, ardından tamamlanan, kapatılan ve iptal edilenleri getirir. Aynı grupta planlanan tarih ve görev kimliği kullanılır. Tarihi olmayanlar ilgili grubun sonunda yer alır. Planlanan tarih sıralamasında da tarihsizler sonda ve eşit tarihler görev kimliğine göre sıralanır. Gerçek göreve atanma tarihi şemada bulunmadığı için bu iki sıralama seçeneği kullanılamaz.

Son tarih geçen ve bitiş kaydı bulunmayan görevde gecikme hesaplanır. Tamamlanan, kapatılan ve iptal edilen görevler kapsam dışıdır. **13 Aralık 2026 kullanıcı kararı** gereği onay bekleyen görev gecikmiş olarak işaretlenmez. Planlanan başlangıç teslim sınırı olarak kullanılmaz.

Devam eden bakım görevlerinde kontrol listesi ilerlemesi benzersiz maddelerden hesaplanır. Yanıt, madde türüyle eşleşen boolean, sayı veya boş olmayan metin olmalıdır. `false` geçerli bir cevaptır. Sıfır maddede ilerleme gösterilmez. Gönderim ve onay mesajı uygun görev durumunda son gerçek onay kaydına dayanır.
