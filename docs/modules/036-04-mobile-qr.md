# PDD-036.04 – QR Tara · PARTIAL

Android için onaylanan mobile_scanner 7.1.4 ve CAMERA izni eklendi. Ana sayfa ve Müşteriler üzerinden açılan kamera yalnız ELEVORA:1 ve standart küçük harfli UUIDv4 kabul eder. İlk okumada tarama kilitlenir. Hata sonrası kullanıcı yeniden başlatır. Başarıda mevcut müşteri detayında ilgili asansör seçilir.

Flutter oturumuyla POST `/api/elevators/resolve-qr` gövdesinde yalnız code gönderilir. Mobil backend organizasyon ve kullanıcıyı oturumdan alır. CRM Web uç noktası WEB oturumu gerektirdiğinden onayla POST `/internal/mobile-auth/resolve-qr` eklendi. Mevcut servis kimliği, aktif mobil personel, organizasyon ve parola oturum sürümleri, aktif müşteri ve asansör ile açık görev ataması denetlenir. Mobil backend ayrıca müşteri detayındaki erişimi kontrol eder. QR içeriği erişim yetkisi vermez.

Ön koşullar CRM V37, mobil auth sağlayıcısı crm ve mevcut servis bağlantısıdır. Paket çözümleme ve kilit dosyası güncellemesi yapılmadı. Test, build, migration, sunucu ve Git işlemi yapılmadı.

Gerçek cihazda iki giriş, izin reddi ve ayarlardan dönüş, flaş, arka plana geçiş, mükerrer okuma, geçersiz etiket, farklı organizasyon, kapalı görev, bağlantı kaybı, süresi biten oturum ve çok asansörlü müşteride doğru seçim manuel doğrulama bekliyor.
