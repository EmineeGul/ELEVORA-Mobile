# PDD-036.07 – QR toplu doğrulama · PARTIAL

2027-01-01 tarihinde PDD-036.01–036.06 için izole doğrulama yapıldı. Ana veritabanı değiştirilmedi. V37 ana ortamda ayrı onay gerektirir.

| Kapsam | Sonuç | Kanıt |
| --- | --- | --- |
| PostgreSQL 17 ve V37 | PASS | V36 şema dökümündeki iki test cihazına ve sonradan eklenen cihaza üç farklı UUID atandı. NULL, tekrar ve yanlış sürüm reddedildi. |
| Backend | PASS | Maven test ile derleme, CRM 109/109, mobil 67/67. Koşullu PostgreSQL testleri dahil. ZXing Core 3.5.3 çözüldü. |
| CRM Web | PASS | Üretim build’i geçti. Yerel Vite ve Chrome’da gerçek Web oturumuyla indirilen PNG, API çıktısıyla aynıydı. ZXing içeriği DB ile eşleşti. Yazdır düğmesinin baskı moduna geçişi ve Chrome PDF çıktısı kontrol edildi. Fiziksel yazıcı denenmedi. |
| Flutter ve Android | PASS | mobile_scanner 7.1.4 çözüldü. İki koşula süslü parantez eklendi. Analyze temiz, 122/122 test geçti. Debug APK üretildi, imza ve CAMERA izni doğrulandı. Eklentinin Kotlin Gradle uyumluluğu için ileriye dönük uyarı var. |
| QR entegrasyonu | PASS | Gerçek CRM ve mobil Spring Boot servisleri yerel HTTP üzerinden çalıştı. Mobil giriş, cihaz bilgileri, iki aktif görev, tamamlanan bakım ve görev detayı doğrulandı. İzole CRM görevleri mobil test DB’sine SQL ile aktarıldı. Otomatik görev aktarımı bu kontrolün dışında kaldı. |
| Kapsam | PASS | Yabancı organizasyon, atamasız teknisyen, silinen, pasif ve bilinmeyen cihaz 404, bozuk kod 400, eksik oturum ve parola sürümü değişimi 401, yetkisiz görev başlatma 403. Mobil token iç servis erişiminde 401 aldı. Yeniden atanan görev yanıttan çıktı. |
| Tekrarlı istekler | PASS | Eşzamanlı dört çağrıda aynı cihaz ve iki görev döndü. QR widget testi geçersiz içeriği reddetti, çift okuma ve çift yeniden denemede birer istek gönderdi, kamera denetleyicisini serbest bıraktı. |
| Fiziksel kamera | BLOCKED | ADB’de bağlı cihaz yoktu. İzin reddi, ayarlardan dönüş, arka plan, flaş, basılı etiket tarama ve iki girişten ekran geçişleri cihazda doğrulanmalı. |

Geçerli bir etiket başka bir asansöre taşınırsa UUID fiziksel konumu kanıtlamaz. İşlem öncesinde ekrandaki kod, seri numarası ve adres cihaz plakası ve konumla karşılaştırılmalıdır. Uyuşmazlıkta görev başlatılmamalıdır.

Geçici PostgreSQL (57384), CRM (56808), mobil (15940), Vite (44640), Chrome (9696) ve derleme süreçleri kapatıldı. 8082 dinlenmiyor.
