# PDD-021.9 ve PDD-021.10 – Takvim Filtreleme ve Plan Uyarıları

Yalnızca mevcut Takvim ve Bakım Planları ekranına aşağıdaki iki işlevi ekle. Paylaşılan tasarımı ve mevcut mimariyi koru.

## PDD-021.9 – Filtreleme

Mevcut takvim verileri üzerinde çalışan filtreleme alanı oluştur:

- Görev türü: Tümü, Bakım, Arıza, Servis.
- Görev durumu.
- Öncelik.
- Müşteri ve asansör (gerçek mevcut bilgiler üzerinden).
- Filtreleri Uygula ve Filtreleri Temizle işlemleri.

Filtreleri takvim noktalarına ve günlük görev zaman çizelgesine uygula.



Üst istatistik kartlarına dokunulduğunda ilgili görev listesini göster. Genel istatistik değerlerini filtrelere göre değiştirme.

## PDD-021.10 – Plan Değişiklikleri ve Saat Çakışmaları

- Mevcut gerçek işlem geçmişinde kayıtlı plan değişikliklerini göster.
- Eski ve yeni planlanan tarihleri yalnızca kayıtlıysa göster.
- Aynı teknisyenin gerçek planlanan zaman aralıkları çakışıyorsa uyarı oluştur.
- scheduledEnd null ise kesin zaman çakışması iddia etme.
- Deadline değerini planlanan bitiş olarak kullanma.
- Aynı başlangıç saatine sahip görevler için ayrı bilgilendirme göster.
- Sahte plan değişikliği veya tahmini bitiş zamanı oluşturma.
- Mevcut veri altyapısı yetersizse sınırlılığı bildir; yeni tablo veya migration oluşturma.

Bu ekran salt okunur plan takibi yapmalıdır. Teknisyene görev planını değiştirme yetkisi verme.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili takvim, provider ve zorunlu veri kaynağı dosyalarını incele.
- Mevcut bileşenleri ve API'leri yeniden kullan.
- Önceki aşamaları yeniden geliştirme.
- Gereksiz refactoring yapma.
- Yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Analyze, Maven, build ve emülatör çalıştırma.
- Mevcut backend sürecine müdahale etme.
- CRM entegrasyonu yapma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Calendar/021-09-10-calendar-filters-and-schedule-alerts.md`



İki aşamayı da prompt indeksine ekle. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-021.11 aşamasına geçme.
