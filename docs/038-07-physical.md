# PDD-038.07 — Fiziksel telefon ve kablosuz çalışma

**02.01.2027 · BLOCKED · 0/12 fiziksel senaryo doğrulandı.** Tüm satırlar aynı imzalı APK ile fiziksel telefonda kanıtlanana kadar PASS verilmez.

Render dağıtımı yapılmadı. Onaylı mobil backend HTTPS adresi henüz yok. Hazır üretim imzalı APK doğrulanmadı. PDD-033 kapsamında oluşturulan upload keystore Git dışında saklanıyor. Gradle release yapılandırması okunabilir keystore, alias ve iki parola bekliyor. Anahtarın kendisi incelenmedi veya değiştirilmedi.

Çalışma alanında yalnız debug APK bulundu. ADB cihaz listesi boştu. Onaylı mobil HTTPS kökü ve `ELEVORA_UPLOAD_*` ortam değişkenleri bu oturumda bulunamadı. [Dağıtım planındaki](038-02-render-neon.md) servis adı canlı adresi kanıtlamaz. [Son provada](038-04-2-rehearsal.md) CRM V36 nesneleri Neon’da eksikti. Portföy aktarımı kullanılacaksa güncel durumu doğrula.

## Manuel doğrulama

Telefon modelini, Android sürümünü, APK sürümünü ve SHA-256 özetini kaydet. Onaylı test hesabı ve test verileri kullan. Her satıra saat, ağ, anonim kayıt referansı ve kişisel bilgilerden arındırılmış kanıt ekle. Parola, belirteç ve bağlantı dizelerini kaydetme.

| No | İşlem ve beklenen sonuç | Sonuç |
|---|---|---|
| 01 | İmzalı release APK’yı fiziksel telefona kur. Sürümü kontrol et. | Bekliyor |
| 02 | USB’yi çıkar, kablosuz hata ayıklamayı kapat, bilgisayarı tamamen kapat. Uygulamayı soğuk başlat. Kalan telefon adımlarında bu koşulları koru. | Bekliyor |
| 03 | Wi-Fi kapalıyken mobil veriyle yeni oturum aç. Güncel görevleri getir. | Bekliyor |
| 04 | Çıkış yap. Mobil veriyi kapat, geliştirme ağından bağımsız Wi-Fi üzerinden tekrar giriş yap. | Bekliyor |
| 05 | Görev listesinden test görevini aç. Kimliği ve durumunu karşılaştır. | Bekliyor |
| 06 | Bakım ekranında izinli test kaydını kaydet ve yeniden getir. | Bekliyor |
| 07 | Arıza ekranında izinli test kaydını kaydet ve yeniden getir. | Bekliyor |
| 08 | Kamerayla test QR kodunu tara. Doğru asansörün açıldığını doğrula. | Bekliyor |
| 09 | Performans ekranındaki dönemi ve değerleri bilinen test verisiyle karşılaştır. | Bekliyor |
| 10 | Test kaydına fotoğraf ve belge yükle. Uygulamayı zorla durdur, ağ değiştir ve yeniden aç. Kayıtları ve iki eki yeniden açıp içeriklerini karşılaştır. | Bekliyor |
| 11 | Telefon işlemlerini bulut istek günlükleriyle eşleştir. HTTPS hedefini, yerel adres veya ngrok kullanılmadığını, backend–Neon TLS bağlantısını ve ilgili kayıtlarla ek referanslarını yetkili salt okunur sorguyla doğrula. | Bekliyor |
| 12 | Yetkili CRM test kaydını mobilde eşleştir. Desteklenen geri aktarımda mobil güncellemeyi CRM’de kontrol et. İki tarafta referans, durum ve zamanı karşılaştır. | Bekliyor |

Sunucu kanıtları sonradan incelenebilir. Telefon işlemlerinin bilgisayar kapalıyken gerçekleştiğini zaman damgalarıyla belgeleyin.
