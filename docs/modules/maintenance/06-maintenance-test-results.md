# Bakım İşlemi doğrulama sonuçları

| Doğrulama | Sonuç |
| --- | --- |
| Maven birim ve PostgreSQL entegrasyon testleri | 33 geçti, 0 hata, 0 atlama. Geçici PostgreSQL kümesinde V1–V4 uygulandı. |
| Maven paketleme | Çalıştırılabilir Spring Boot paketi üretildi. |
| Flutter birim ve widget testleri | 45 geçti. |
| Flutter analyze | Sorun bulunmadı. |
| Yerel Flyway | V4 başarıyla uygulandı. |
| Yerel geliştirme örneği | PDD-011-TEST görevi iki kategori ve üç maddeyle doğrulandı. |
| Emülatör ve cihaz | Manuel doğrulama bekliyor. |

Backend otomasyonu eşzamanlı form açma ve kaydetme, dinamik liste yükleme, yabancı madde ve organizasyon kapsamı, geçersiz enum, yetkisiz Uygulanamaz, atomik geri alma, taslak geri yükleme, başlangıç ve görev durumunu koruma, kritik uygunsuzluk geçmişi, özet doğrulaması ve boş liste senaryolarını kapsar. Flutter otomasyonu dinamik kategori, uygunsuzluk özeti, yükleme ve yetki hatası, boş liste, geçerli Uygulanamaz ilerlemesi, kritik giderilme değerlendirmesi, kayıt hatası ve başarılı kayıt sonrası çıkışı kapsar.

Geçici PostgreSQL kümeleri ve yerel doğrulama için başlatılan backend kapatıldı. Android emülatöründe otomatik etkileşim veya APK yükleme yapılmadı.

## Manuel doğrulama

1. Yerel mobil backend'i 8082'de çalıştırın ve mevcut yerel saha personeli hesabınızla giriş yapın.
2. Görevler sekmesinde PDD-011-TEST görevini açın. Görevi başlatın ve Bakım İşlemi ekranına geçtiğini doğrulayın.
3. İki kategoriyi açıp Uygulanamaz izni verilen ve verilmeyen maddeleri karşılaştırın. Zorunlu gerekçe eklenince ilerleme değişimini kontrol edin.
4. Kritik bir uygunsuzluğu geçici müdahale ile kaydedin. Genel değerlendirmede yalnızca Kullanıma uygun değil seçilebildiğini doğrulayın. Giderilme ve yeniden kontrol bilgilerini kaydedip seçenekleri tekrar kontrol edin.
5. Teknisyen açıklaması ve bakım işlemlerini kaydedin. Görev Detayı üzerinden devam edin ve kaydın, geçen sürenin ve aktif Görevler sekmesinin korunduğunu doğrulayın.
6. Klavye açıkken son alanları, alt sekme geçişini, sistem geri tuşunu, Kaydet ve Çık ile Kaydetmeden Çık işlemlerini ve işlem özeti hazırlık bildirimini kontrol edin.
