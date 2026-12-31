# PDD-021.6 – Günlük Görev Zaman Çizelgesi

Yalnızca Takvim ve Bakım Planları ekranındaki günlük görev zaman çizelgesini geliştir.

## Yapılacak tek iş

Mevcut CalendarProvider üzerinden alınan gerçek görevleri seçilen tarihe göre listele.



Takvimin altında:

- Seçilen tarihi Türkçe göster.
- Planlanan görev sayısını göster.
- Görevleri planlanan başlangıç saatine göre sırala.
- Sol tarafta saat, sağ tarafta kompakt görev kartı bulunan dikey zaman çizelgesi oluştur.

Görev kartlarında mevcut gerçek verilerden şunları göster:

- Görev numarası ve türü.
- Müşteri ve asansör bilgileri.
- Planlanan başlangıç saati.
- Planlanan bitiş saati, mevcutsa.
- Görev durumu ve önceliği.
- Konum, mevcutsa.
- Görev detayına geçiş bağlantısı.

Bakım için turkuaz, arıza için turuncu, servis için mavi renk kullan.



Mevcut Görevlerim kartlarını ve görev detayına yönlendirme mekanizmasını mümkün olduğunca yeniden kullan.



Tarih değiştiğinde liste güncellenmelidir.



Görev bulunmadığında “Bu Tarihte Göreviniz Yok” mesajını göster.



Eksik müşteri, konum veya saat bilgilerini uydurma. Deadline değerini planlanan bitiş olarak kullanma.

## Token ve kapsam sınırı

- Yalnızca calendar_screen.dart, calendar_provider.dart, calendar_task.dart ve gerekli görev kartı/yönlendirme dosyalarını incele.
- Bütün projeyi tarama.
- Backend ve veritabanını değiştirme.
- Mevcut istatistikleri ve takvim görünümlerini bozma.
- Yaklaşan bakım, geciken görev ve filtreleme bölümlerini geliştirme.
- Yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Analyze, build, Maven veya emülatör çalıştırma.
- Backend sürecine müdahale etme.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Calendar/021-06-daily-task-timeline.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme.



En fazla 5 maddelik sonuç raporu ver ve dur. PDD-021.7 aşamasına geçme.
