# PDD-021.4 – Takvim API Entegrasyonu

Yalnızca mevcut Flutter takvim ekranını PDD-021.3 kapsamında oluşturulan backend endpointine bağla.

## Yapılacak tek iş

Aşağıdaki endpointten gerçek görev verilerini al:



`GET /api/tasks/calendar?startDate=YYYY-MM-DD&endDate=YYYY-MM-DD`



Veri sözleşmesi:



`id`, `number`, `type`, `status`, `priority`, `scheduled`, `scheduledEnd`, `deadline`, `customerId`, `elevatorId`, `location`.

- Mevcut yetkilendirilmiş API istemcisini kullan.
- Gerekli Flutter modelini ve veri bağlantısını oluştur.
- Görüntülenen takvim aralığına göre görevleri getir.
- Gün, hafta veya ay değiştiğinde gerekli verileri güncelle.
- Aylık takvimde gerçek görev tarihlerini renkli noktalarla göster.
- Bakım için turkuaz, arıza için turuncu, servis için mavi kullan.
- Görevleri organizasyon saat dilimine göre doğru tarihle eşleştir.
- Yükleniyor, bağlantı hatası ve boş veri durumlarını ayır.
- Eski API yanıtlarının yeni seçilen takvim görünümünü yanlışlıkla güncellemesini engelle.
- Gereksiz tekrarlanan API isteklerinden kaçın.

`scheduledEnd` ve `location` null olabilir. Eksik değerleri uydurma. `deadline` değerini planlanan bitiş olarak kullanma.

## Token ve kapsam sınırı

- Yalnızca `calendar_screen.dart` ve gerekli model, service, repository dosyalarını incele.
- Bütün projeyi tarama.
- Mevcut tasarımı bozma.
- Backend veya veritabanını değiştirme.
- İstatistik, görev kartları ve gelişmiş filtreleme geliştirme.
- Yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Analyze, build veya emülatör çalıştırma.
- Backend başlatma veya mevcut 8082 sürecine müdahale etme.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Calendar/021-04-calendar-api-integration.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme.



En fazla 5 maddelik sonuç raporu ver ve dur. PDD-021.5 aşamasına geçme.
