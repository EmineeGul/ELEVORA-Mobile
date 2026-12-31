# PDD-021.3 – Backend Takvim Veri Servisi

ELEVORA Mobile projesinde yalnızca takvim ekranının görev verilerini sağlayacak salt okunur backend API'sini geliştir.

## Yapılacak tek iş

Mevcut görev altyapısını kullanarak aşağıdaki endpointi oluştur:



`GET /api/tasks/calendar?startDate=YYYY-MM-DD&endDate=YYYY-MM-DD`



Mevcut bir endpoint aynı gereksinimi karşılıyorsa yeniden kullan.



Belirtilen tarih aralığında planlanan ve giriş yapan kullanıcıya atanmış görevleri getir.



Mevcut verilerden aşağıdaki bilgileri döndür:

- Görev ID ve numarası.
- Görev türü.
- Görev durumu.
- Öncelik.
- Planlanan başlangıç ve bitiş zamanı.
- Müşteri, asansör ve konum bilgileri (mevcutsa).

Görevleri planlanan başlangıç zamanına göre sırala.



Tarih aralığını doğrula ve mevcut organizasyon saat dilimi yaklaşımını koru. Seçilen bitiş gününün tamamını kapsa. İstek aralığını en fazla 62 günle sınırla.



Kullanıcı ve organizasyon izolasyonunu backend seviyesinde uygula. Başka personelin görevlerini döndürme.



Eksik müşteri veya asansör bilgilerini uydurma.

## Token ve kapsam sınırı

- Yalnızca ilgili görev controller, service, repository, entity ve DTO dosyalarını gerektiği ölçüde incele.
- Bütün projeyi tarama.
- Mevcut sorguları ve DTO yapılarını mümkün olduğunca yeniden kullan.
- Yeni tablo veya migration oluşturma.
- Flutter kodlarına müdahale etme.
- İstatistik, gecikme hesabı ve gelişmiş filtreleme geliştirme.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Maven, build, analyze veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden aşağıdaki dosyaya kaydet:



`prompts/Modules/Calendar/021-03-calendar-backend-service.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme.

## Sonuç raporu

En fazla 5 maddede değiştirilen dosyaları, endpointi, veri sözleşmesini, varsa engelleri ve PDD arşiv durumunu bildir.



Görev tamamlandığında dur. PDD-021.4 aşamasına geçme.
