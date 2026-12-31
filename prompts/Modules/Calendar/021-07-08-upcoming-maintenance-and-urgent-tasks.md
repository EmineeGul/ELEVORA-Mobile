# PDD-021.7 ve PDD-021.8 – Yaklaşan Bakımlar, Geciken ve Acil Görevler

Takvim ekranına paylaşılan tasarıma uygun iki bölüm ekle.

## PDD-021.7 – Yaklaşan Bakım Planları

- Önümüzdeki 7 gün içerisindeki tamamlanmamış ve iptal edilmemiş planlı bakım görevlerini göster.
- Görev numarası, müşteri, asansör, planlanan tarih ve saat bilgilerini mevcut verilerden getir.
- Tarihe göre sırala.
- Görev detayına geçişi sağla.

## PDD-021.8 – Geciken ve Acil Görevler

- Teslim sınırı geçmiş, teknik işlemleri tamamlanmamış görevleri göster.
- Yönetici onayı bekleyen, tamamlanan ve iptal edilen görevleri gecikenlere dahil etme.
- Yüksek ve kritik öncelikli, kapanmamış görevleri acil olarak göster.
- Aynı bölümde mükerrer görev oluşturma.
- Gecikme süresini gerçek teslim sınırından hesapla.
- Görev detayına geçişi sağla.

## Ortak kurallar

Mevcut CalendarProvider, API, görev kartları ve istatistik iş kurallarını yeniden kullan.



Bölümler seçilen takvim ayından bağımsız olarak güncel tarihi esas almalıdır. Yalnızca görüntülenen ayın verileriyle sınırlı kalma. Mevcut API yetersizse sadece gerekli sorguyu ekle.



Gerçek veri kullan. Yükleniyor, hata ve boş liste durumlarını ayır. Mevcut tasarımı koru.

## Token tasarrufu

- Bütün projeyi tarama.
- Yalnızca ilgili takvim dosyalarını ve zorunlu API bağlantılarını incele.
- Önceki geliştirmeleri tekrar inceleme veya yeniden yazma.
- Yeni tablo, migration veya bağımlılık oluşturma.
- Test yazma veya çalıştırma.
- Analyze, Maven, build veya emülatör çalıştırma.
- Mevcut backend sürecine müdahale etme.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Calendar/021-07-08-upcoming-maintenance-and-urgent-tasks.md`



Prompt indeksinde iki aşamayı da belirt. Stitch promptunu arşivleme.



En fazla 5 maddelik kısa sonuç raporu ver ve dur. PDD-021.9 aşamasına geçme.
