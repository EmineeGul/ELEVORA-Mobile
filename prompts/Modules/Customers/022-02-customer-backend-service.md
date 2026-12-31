# PDD-022.2 – Backend Müşteri Veri Altyapısı

Yalnızca Müşteriler ekranı için salt okunur backend API'sini geliştir.

## Yapılacak iş

`GET /api/customers` endpointini oluştur.



Mevcut görev kayıtları üzerinden giriş yapan teknisyenin erişim yetkisi bulunan müşterileri listele.



Mevcut verilerden aşağıdaki bilgileri döndür:

- Müşteri ID, adı, kodu ve türü.
- Bina ve asansör sayıları.
- Aktif görev ve açık arıza sayıları.
- Yetkili kişi ve iletişim bilgileri.
- Adres bilgisi.
- Yaklaşan bakım tarihi.
- Son tamamlanan işlem tarihi.

Yalnızca mevcut veri modelinde gerçekten bulunan bilgileri kullan. Bulunmayan alanları null döndür. Bilinmeyen sayıları sıfır olarak gösterme.



Aynı müşteriyi birden fazla listeleme. Asansörleri benzersiz kimlikleri üzerinden say.



Kullanıcı ve organizasyon izolasyonunu backend seviyesinde uygula. Başka teknisyenlerin görevlerini veya yetkisiz müşteri bilgilerini döndürme.



Müşteri oluşturma, düzenleme ve silme endpointleri ekleme.



Mevcut veri modeli yetersizse sınırlılığı kısa raporla. Yeni tablo veya migration oluşturmadan mevcut altyapıyla mümkün olan kısmı tamamla.

## Token ve kapsam sınırı

- Bütün projeyi tarama.
- Yalnızca ilgili görev entity, repository ve gerekli API dosyalarını incele.
- Mevcut sorguları mümkün olduğunca yeniden kullan.
- CRM entegrasyonu yapma.
- Flutter kodlarına müdahale etme.
- Sahte veri oluşturma.
- Yeni bağımlılık ekleme.
- Test yazma veya çalıştırma.
- Maven, analyze, build veya emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Customers/022-02-customer-backend-service.md`



Prompt indeksini güncelle. Stitch promptunu arşivleme.



En fazla 5 maddede sonucu ve mevcut veri sınırlılıklarını bildir. Görevi tamamla ve dur. PDD-022.3 aşamasına geçme.
