# PDD-021.5 – Takvim Görev İstatistikleri

Yalnızca Takvim ve Bakım Planları ekranının üst bölümündeki dört istatistik kartını geliştir.

## Yapılacak tek iş

Paylaşılan tasarım görseline uygun, iki sütunlu dört kompakt kart oluştur:

- Bugünkü Görevler
- Bu Haftaki Görevler
- Yaklaşan Bakımlar
- Geciken Görevler

İstatistikleri gerçek backend verilerinden hesapla.



İş kuralları:

- Bugünkü görevler: Bugün için planlanmış, iptal edilmemiş görevler.
- Bu haftaki görevler: Pazartesi–Pazar aralığındaki iptal edilmemiş görevler.
- Yaklaşan bakımlar: Önümüzdeki 7 gün içerisindeki tamamlanmamış ve iptal edilmemiş planlı bakım görevleri.
- Geciken görevler: Teslim sınırı geçmiş ve teknik işlemleri henüz tamamlanmamış görevler. Yönetici onayı bekleyen, tamamlanan ve iptal edilen görevleri dahil etme.

Organizasyon saat dilimini ve mevcut görev durumlarını kullan.



İstatistikler seçilen takvim ayından bağımsız olarak güncel tarihi esas almalıdır.



Öncelikle mevcut dashboard istatistik altyapısını yeniden kullan. Mevcut API yeterli değilse yalnızca gerekli istatistik sorgusunu ekle. Görüntülenen takvim aralığındaki eksik verilerden genel istatistik hesaplama.



Sabit veya sahte sayılar kullanma. Veri yüklenemediğinde sıfır göstererek kullanıcıyı yanıltma.



Kartlara dokunarak filtreleme özelliğini sonraki filtreleme aşamasına bırak.

## Token ve kapsam sınırı

- Yalnızca takvim ekranı, calendar_provider ve doğrudan ilgili istatistik dosyalarını incele.
- Bütün projeyi tarama.
- Mevcut bileşenleri yeniden kullan.
- Yeni tablo, migration veya bağımlılık oluşturma.
- Görev listesi, zaman çizelgesi veya filtreleme geliştirme.
- Test yazma veya çalıştırma.
- Analyze, build, Maven veya emülatör çalıştırma.
- Çalışan backend sürecine müdahale etme.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Calendar/021-05-calendar-task-statistics.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme.



En fazla 5 maddelik sonuç raporu ver ve dur. PDD-021.6 aşamasına geçme.
