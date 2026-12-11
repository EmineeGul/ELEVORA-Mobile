# Açık tasarım kararları

## Kesinleşmiş kararlar

- Ayrı uygulamalar, Spring Boot backend’leri, PostgreSQL veritabanları ve REST sınırı.
- CRM ana kimlik, ortak iş verisi, yetki ve nihai karar kaynağıdır. Mobile Backend, oturum ve saha çalışma verisinin sahibidir.
- İki temel mobil rol, doğrulanmış backend tenant kapsamı ve yerel tenant FK’leri. 22 başlangıç tablosu korunur.
- Bu PDD model ve dokümantasyonu kapsar. Fiziksel uygulama PDD-004 kapsamındadır.

## Uygulamadan önce onay ve doğrulama

| Konu | Tasarım önerisi ve gereken karar |
| --- | --- |
| Mobil kimlik doğrulama | CRM’nin yönetici ve saha erişimini doğrulayan resmi mobil sözleşmesi gerekir. Teknik inceleme PDD-003’te WEB/MOBILE/NONE, PDD-002’de MOBILE_ONLY ifadesini bildirir. Yetkili CRM değerleri, yönetici erişim politikası, zorunlu parola değişimi, oturum sürümü, iptal yayılımı ve bağlantı kesintisinde doğrulama davranışı teyit edilmeli. |
| Hesap güncelleme | FR-062 için ad/e-posta CRM izdüşümü olarak ele alındı. Mobil telefon/profil fotoğrafı sahipliği, yöneticinin personel erişim ayarı ve FR-063 parola işlemi sözleşmesi onay bekler. |
| Rol ilişkisi | İki sabit rol için ilişki katmanı CRM eşleme ve atanma bilgisi sağlar. Tek rol kesinleşirse kullanıcı üzerinde role FK daha sade bir alternatif olur. Başlangıç modeli tabloları korur ve kullanıcı başına en çok bir eşleme önerir. |
| Bakım onayı | Görev onayının bakımı/desteği kendiliğinden tamamlamadığı bildirildi. Ortak görev onayı mı bağımsız bakım onayı mı olacağı ve CRM’de adımların koordinasyonu doğrulanmalı. |
| Form revizyonu ve isimler | Her düzeltmeye yeni satır, tipli form FK’si ve onay satırında korunan gönderim görüntüsü önerildi. `onay_islemleri.form_surumu` görev genelinde gönderim sırası anlamına gelir, tipli FK’de form revizyonu kullanılır. Alanın `gonderim_surumu` olarak adlandırılması ve JSONB görüntü kapsamı onay bekler. Bir görevde bir form ailesi, bir maddeye bir güncel cevap ve genel görev için formsuz onay tasarım varsayımlarıdır. |
| İmza kapsamı | İmza için iki tipli revizyon alanı eklendi. FR-056’daki genel operasyon imzasının bakım veya müdahale formu bulunmayan göreve uygulanıp uygulanmayacağı açık. İmza anında dondurma, yeni imza ve CRM kabul hedefi onay bekler. |
| Medya ve dosya | Özel nesne referansı ve SHA-256 önerildi. Fotoğraf `fotograf_kategorisi` ASCII olarak yazıldı. CRM dosya koleksiyonunu ayırmak için `crm_dosya_kaynagi` önerildi. Depolama, imha, bakım fotoğrafı bağlama ve geçici yükleme temizliği belirlenmeli. FR-021’in genel dosya parçası JPEG/PNG modeliyle kapsanmaz. Desteklenecek ek türleri ve model etkisi onay gerektirir. |
| Bakım takvimi, destek görünümü ve erişim | FR-031 ve FR-040–042, mobil göreve bağlı olmayan kayıtları da kapsıyorsa CRM’den doğrudan yetkili liste ve detay okuması gerekir. FR-027 ile BR-002 arasında tamamlanmış ve sonradan yeniden atanmış görevlerin görünürlüğü netleşmeli. Çoklu personel ataması açık kalır. |
| Kuyruk | Lease alanları işleyici çakışmasını, tipli CRM sürümleri eski yazmayı önlemek için önerildi. CRM idempotency, sonuç sorgusu, retry politikası, CRM değişikliklerinin edinimi, hizmet kimliği ve kısmi başarının uzlaştırılması doğrulanmalı. |
| Bildirim | Uygulama içi kayıt, kararlı olay kimliği ve başlangıçta kapalı tercihler önerildi. Push sağlayıcı, varsayılan tercihler, yaklaşan bakım hatırlatma kuralları ve zamanlama belirlenmeli. IOS cihaz değeri kapasite tanımıdır, ilk platform kapsamı Android’dir. |
| Çevrimdışı çalışma | Backend kuyruğu ağ kesintisinde CRM teslimatını yönetir. Cihazda offline yazma, yerel şifreleme, eşitleme ve çakışma UX’i ayrı kapsam kararıdır. |
| Güvenlik ve saklama | RLS, saklama süreleri, yetkili silme, idempotency kayıt ömrü, yedek/nesne imhası ve KVKK uygulama gereksinimleri bu tasarımda açık kalır. |
| Maliyet ve tarih | Birim maliyetin para birimi ve erişim kapsamı belirlenmeli. Türetilmiş süre, okundu bayrağı ve tarihsel CRM hedef kopyası bilinçli tekrar olarak tutuldu. |
| Akademik tablo şartı | PDD-002 15 tablo şartının sayım kurallarını açık bırakır. 22 fiziksel mobil tablo önerildi. Ortak sözlük, ilişki ve operasyonel tabloların hangi ölçütle sayıldığı akademik değerlendirme sahibinin teyidine bağlıdır. |

Tasarım varsayımları, mevcut gereksinim metinlerinde değişikliğe dönüşmeden önce yukarıdaki kararlarla birlikte gözden geçirilmelidir.
