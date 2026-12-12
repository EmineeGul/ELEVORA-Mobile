# PDD-007-B yerel kimlik doğrulama test sonuçları

12 Aralık 2026. Yalıtılmış PostgreSQL veritabanında Maven Wrapper `verify` çalıştırıldı. 14 entegrasyon, 3 JWT birim ve 1 bootstrap testi geçti. Flutter analizi temiz, 29 test başarılı. Pixel 6a AVD'de debug uygulaması derlendi, kuruldu ve ana aktivite açıldı.

Yerel 8082, `mvn spring-boot:run` ile PDD-005-R02 yapılandırmasından çalıştı ve V3 uygulandı. CRM'nin 8081 portunda dinleyici görülmedi. Geçici test veritabanındaki negatif testler geliştirme hesabı kayıtlarını değiştirmedi.

| Senaryo | Durum | Kanıt |
| --- | --- | --- |
| TC-007B-01 | PASS | Yalıtılmış PostgreSQL’de gerçek BCrypt ve REST akışı ile yönetici girişi. |
| TC-007B-02 | PASS | Yalıtılmış PostgreSQL’de gerçek BCrypt ve REST akışı ile saha personeli girişi. |
| TC-007B-03 | PASS | Yanlış parola HTTP 401. |
| TC-007B-04 | PASS | Bilinmeyen e-posta HTTP 401. |
| TC-007B-05 | PASS | Pasif kullanıcı HTTP 403. |
| TC-007B-06 | PASS | Pasif kuruluş HTTP 403. |
| TC-007B-07 | PASS | Yönetici profili `COMPANY_ADMIN`. |
| TC-007B-08 | PASS | Saha profili `FIELD_PERSONNEL`. |
| TC-007B-09 | PASS | Geçerli JWT ile profil HTTP 200. |
| TC-007B-10 | PASS | Değiştirilmiş ve süresi geçmiş JWT HTTP 401. |
| TC-007B-11 | PASS | Refresh rotasyonu yeni token döndürür. |
| TC-007B-12 | PASS | Eski refresh token HTTP 401. Paralel iki yenilemede bir işlem başarılı. |
| TC-007B-13 | PASS | Logout HTTP 204. |
| TC-007B-14 | PASS | Kapatılan oturumun access ve refresh tokenları reddedilir. |
| TC-007B-15 | PASS | Saha rolünün yönetim işlemi HTTP 403. |
| TC-007B-16 | PASS | Tenant kapsamı dışındaki yönetim isteği HTTP 403 ve farklı tenant içeren imzalı kimlik HTTP 401. |
| TC-007B-17 | PASS | CRM portu kapalı ve adaptör bean'i yokken yalıtılmış PostgreSQL hesaplarıyla giriş doğrulandı. |
| TC-007B-18 | PASS | İki CRM ayarı boşken yerel giriş doğrulandı. |
| TC-007B-19 | PASS | Kurulum iki kez çalıştırıldı. Tek kuruluş, iki hesap ve iki rol ataması kaldı. İlk parolalarla giriş başarılı. Bu tekrar testi yalıtılmış PostgreSQL’de yapıldı. |
| TC-007B-20 | PASS (widget) | Yerel yönetici yanıtı geçici rol ekranını açtı, çıkış giriş ekranına döndü. |
| TC-007B-21 | PASS (widget) | Yerel saha yanıtı geçici rol ekranını açtı, çıkış giriş ekranına döndü. |
| TC-007B-22 | PASS | Saklanan değer düz metinden farklı ve BCrypt ile doğrulanıyor. |
| TC-007B-23 | PASS (Flutter) | Saklanan oturum açılışta `/me` ile doğrulanıyor. Süresi dolan access token refresh yoluyla yenileniyor. |
| TC-007B-24 | PASS | Eski role ait JWT reddediliyor, refresh güncel rolü yansıtıyor ve pasifleştirme erişimi kapatıyor. |

## Kalıcı yerel hesaplar ve emülatör

Geliştirme veritabanında kuruluş ID `1`, şirket yöneticisi ID `1` ve saha personeli ID `2` doğrulandı. İki hesap aktif, mobil erişime açık ve CRM kimlik alanları boş. CRM kapalıyken iki kalıcı hesabın gerçek API giriş ve profil çağrıları HTTP 200, çıkış çağrıları HTTP 204 döndürdü. Yöneticinin ilk iki giriş denemesi HTTP 401 döndürdü. Geliştiricinin onayıyla yalnızca bu yerel hesabın parolası maskeli ve teyitli girdiyle sıfırlandı, ardından giriş başarılı oldu. Emülatörde iki kalıcı hesapla giriş henüz doğrulanmadı.

## Değişiklik kapsamı

- Backend yerel sağlayıcı, auth servisi, profil eşleme, kullanıcı ile kuruluş entity'leri, kullanıcı ve oturum erişimi, BCrypt yapılandırması ve tek seferlik hesap kurulumunu kapsar. CRM REST adaptörü kaynakta korunur.
- `V3__local_authentication_support.sql` uygulanmış ve 22 uygulama tablosu canlı mobil şemada sayılmıştır. V1 ve V2 Flyway doğrulamasından geçti.
- Flutter'da profil ayrıştırma ve doğrulanmış oturumun geçici rol ekranı eklendi. İki rolün giriş ve çıkış widget testleri çalıştırıldı.
- Resmî prompt ekle SHA-256 düzeyinde eşleşir. Mimari karar, yerel hesaplar, veri sözlüğü, ERD, kısıtlar, API sözleşmesi, README, prompt indeksi ve izlenebilirlik güncellendi.
