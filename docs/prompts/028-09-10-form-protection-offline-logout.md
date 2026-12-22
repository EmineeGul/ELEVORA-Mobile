# PDD-028.9 ve PDD-028.10 – Form Koruması ve Güvenli Çevrimdışı Çıkış

Proje: C:\Mobil\ELEVORA Mobile



Bu prompt kapsamında yalnızca aşağıdaki iki geliştirmeyi sırayla gerçekleştir.

## Görev 1 – PDD-028.9: Açık Form Bilgilerinin Korunması

- Bakım, arıza ve servis işlem formlarının oturum yenileme sırasındaki davranışını incele.
- Otomatik token yenileme, arka plandan dönüş ve geçici bağlantı hatalarında girilmiş form bilgilerinin sıfırlanmasını engelle.
- Auth provider güncellemelerinin form bileşenlerini gereksiz yere yeniden oluşturmasını engelle.
- Metinleri, seçimleri, kontrol listesi cevaplarını ve kaydedilmemiş işlem bilgilerini koru.
- Uygulamanın tamamen kapatılması durumunda mevcut taslak saklama mekanizmasını kullan. Gerekliyse hassas taslaklar için güvenli yerel saklama uygula.
- Taslakları kullanıcı, organizasyon ve görev kimliğiyle ilişkilendir.
- Başka kullanıcıların veya şirketlerin taslaklara erişmesini engelle.
- Kesin oturum iptalinde taslakları yetkisiz erişime kapat.
- Başarılı sunucu kaydı doğrulanmadan taslakları silme.
- Mevcut fotoğraf ve belge yönetimini bozma.
- İkinci bir genel çevrimdışı senkronizasyon sistemi oluşturma.
- Mevcut ekran tasarımlarını değiştirme.

## Görev 2 – PDD-028.10: Çevrimdışı Çıkış ve Oturum İptali

- Mevcut logout ve sunucu oturum iptal mekanizmasını incele.
- İnternet varken ilgili mobil oturumun sunucu tarafında iptal edilmesini sağla.
- İnternet yokken kullanıcının cihazdaki oturumunu güvenli şekilde kapatabilmesini sağla.
- Çevrimdışı çıkışta normal access ve refresh tokenları aktif oturum deposundan temizle.
- Sunucu iptali bekliyorsa bu durumu güvenli şekilde takip et.
- Mevcut sözleşme destekliyorsa yalnızca ilgili oturumu iptal edebilen, normal erişim yetkisi vermeyen güvenli bir iptal mekanizması kullan.
- Güvenli iptal için gerekli sunucu desteği yoksa kontrolsüz token saklama veya sahte başarı oluşturma; teknik sınırlamayı raporla.
- Bağlantı geri geldiğinde bekleyen iptali güvenli ve idempotent şekilde tamamla.
- Bekleyen iptal işleminin yeni açılan oturumu veya başka cihaz oturumlarını etkilemesini engelle.
- Çıkış sırasında devam eden refresh ve doğrulama işlemlerinin eski oturumu yeniden oluşturmasını engelle.
- Kullanıcıya yerel çıkış ile sunucu iptali arasındaki farkı gerektiğinde bildir.
- Kaydedilmemiş form bilgileri varsa mevcut çıkış onay mekanizmasını koru.
- CRM Web oturumlarını ve diğer cihazların bağımsız oturumlarını etkileme.
- PDD-028.2 ile PDD-028.8 arasındaki güvenlik geliştirmelerini koru.

## Token tasarrufu kuralları:

- Yalnızca bu iki görevle doğrudan ilgili dosyaları ve geçerli AGENTS.md dosyalarını incele.
- Tüm repoyu tarama.
- Mevcut mekanizmaları yeniden kullan.
- Gereksiz refactoring veya yeni bağımlılık ekleme.
- Zorunlu olmadıkça backend değişikliği yapma.
- CRM Web tarafını değiştirme.
- Yeni migration gerekiyorsa gerekçesini raporla; canlı veritabanına uygulama.
- Test yazma veya çalıştırma.
- Build, analyze veya uygulama başlatma.
- Commit veya push yapma.

Bu birleşik promptu PDD arşivine kaydet ve README indeksinde her iki aşamayı ayrı ayrı takip et.



Her görev için ayrı TAMAM, KISMİ veya EKSİK sonucu ver.



En fazla 6 maddelik kısa rapor hazırla:

1. PDD-028.9 sonucu.
2. Form ve taslak güvenliği.
3. PDD-028.10 sonucu.
4. Çevrimdışı çıkış ve sunucu iptal davranışı.
5. Değiştirilen dosyalar.
6. Bekleyen doğrulamalar ve teknik sınırlamalar.

İki görev tamamlandığında dur. PDD-028.11 aşamasına geçme.
