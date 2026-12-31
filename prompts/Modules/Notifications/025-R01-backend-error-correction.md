# PDD-025-R01 – Backend Hatalarının Giderilmesi

VS Code üzerinde backend dosyalarında kırmızı hata işaretleri bulunuyor.



Özellikle aşağıdaki dosyalardaki hataları incele:

- ReportRepository.java
- DeliveryServiceImpl.java
- NotificationServiceImpl.java
- ReportServiceImpl.java

## Yapılacak işlemler

- Mevcut IDE hata mesajlarını ve ilgili kod satırlarını incele.
- Hataların kök nedenlerini belirle.
- Import, metot imzası, DTO, repository sorgusu, tip uyumsuzluğu ve servis bağlantısı hatalarını kontrol et.
- Bir hatanın diğer dosyalarda zincirleme hatalara neden olup olmadığını belirle.
- Gerçek kod hatalarını minimum değişiklikle düzelt.
- Gerekirse yalnızca backend için bir kez `mvn -q -DskipTests compile` çalıştırarak derleme doğrulaması yap.
- Derleme başarılı olmasına rağmen IDE hataları devam ediyorsa Java dil sunucusu kaynaklı olabilecek sorunları raporla.

## Kesin sınırlar

- Bütün projeyi baştan sona tarama.
- Yalnızca hata bulunan dosyaları ve doğrudan ilişkili sınıfları incele.
- Çalışan özellikleri bozma.
- Hataları gizlemek için kod silme veya doğrulamaları kaldırma.
- Güvenlik ve organizasyon izolasyonu kurallarını değiştirme.
- Gereksiz refactoring yapma.
- Yeni özellik, tablo, migration veya bağımlılık ekleme.
- CRM entegrasyonu yapma.
- Test yazma veya çalıştırma.
- Flutter build ve emülatör çalıştırma.
- Backend başlatma.
- Git commit veya push yapma.

## PDD arşivleme

Bu promptu değiştirmeden şu dosyaya kaydet:



`prompts/Modules/Notifications/025-R01-backend-error-correction.md`



Prompt indeksini güncelle.



En fazla 5 maddelik sonuç raporu ver:

- Tespit edilen hataların kök nedenleri.
- Düzeltilen hatalar.
- Değiştirilen dosyalar.
- Derleme doğrulama sonucu.
- Kalan hatalar veya sınırlılıklar.

Hataları giderdikten sonra dur. PDD-025.12 veya PDD-026 aşamasına geçme.
