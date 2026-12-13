# PDD-008 — Görsel doğrulama

Önceki debug derlemesinde Pixel 6a üzerinde gerçek mobil backend ve izole PostgreSQL fixture ile saha personeli girişi, özet, bildirim rozeti, acil ve günlük görevler, yaklaşan bakımlar, hızlı işlemler, sabit çubuklar ve Takvim sekmesine geçiş gözlendi. Üst, orta ve alt ekran görüntüleri bu derlemeden alınmıştır. Son metin rengi ve ikon düzenlemeleri Flutter analiz ve widget testlerinden geçti. Son APK üzerinde manuel kabul doğrulaması bekliyor.

- [Üst bölüm](screenshots/pixel6a-ust.png)
- [Orta bölüm](screenshots/pixel6a-orta.png)
- [Alt bölüm](screenshots/pixel6a-alt.png)

## Geliştiricinin manuel kabul kontrolleri

- Pixel 6a üzerinde saha personeli ile giriş yapın. Ad ve soyadı, şirketi, avatarı, Türkçe tarihi ve rol etiketini doğrulayın.
- Stitch referansına göre son sürümün renklerini, tipografisini, kart oranlarını ve ikonlarını karşılaştırın. Uzun metinlerde ve dar ekranda taşma olmadığını kontrol edin.
- Görevli test hesabında sayıları, yüzdelik ilerlemeyi, acil ve günlük kartları, bakım tarihlerini ve okunmamış bildirim rozetini kontrol edin.
- Üst ve alt çubukların kaydırma sırasında sabit kaldığını ve en alttaki hızlı işlemlerin tamamının erişilebilir olduğunu doğrulayın.
- Beş sekmeyi, görev ve bakım bağlantılarını, hızlı işlemleri, bildirim hedefini ve Ayarlar üzerinden çıkışı kontrol edin. Şirket yöneticisi girişinde mevcut geçici ekranı doğrulayın.
- Görevsiz ve bildirimsiz hesapta sıfır değerleri, boş durumları ve rozetin gizlenmesini kontrol edin. Mobil backend kullanılamadığında Türkçe hata, Tekrar Dene ve aşağı çekerek yenilemeyi doğrulayın. Geçersiz oturumda giriş ekranına dönüşü kontrol edin.

Emülatör kabul kontrolleri geliştirici tarafından manuel yürütülür. Bu liste son sürüm için tamamlanmış bir doğrulama kaydı değildir.
