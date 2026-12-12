# PDD-007-A-V01 saha personeli doğrulama sonuçları

12 Aralık 2026. PostgreSQL sorguları `BEGIN READ ONLY` ve `ROLLBACK` ile çalıştırıldı. Backend süreçleri başlatılmadı ve giriş isteği gönderilmedi. Yerel yapılandırmada yalnızca CRM alanlarının doluluk durumu incelendi.

## CRM hesabı

| Kontrol | Beklenen | Durum | Gerçek sonuç ve yöntem |
| --- | --- | --- | --- |
| 1. Hesap | Ahmet Yılmaz kaydı bulunur. | FAIL | Giriş ve personel e-posta alanlarında, ayrıca kuruluş içi ad ve soyad kontrolünde 0 eşleşme. |
| 2. Kimlikler | Personel ID ve kuruluş ID okunur. | BLOCKED | Personel ID ve kuruluş bağlantısı yok. Hedef kuruluş ID `1`. |
| 3. Ortak kuruluş | Personel ve yönetici aynı kuruluşa bağlıdır. | BLOCKED | Yönetici kuruluş ID `1`. Personel kaydı yok. |
| 4. Aktiflik | Personel aktif. | BLOCKED | Personel kaydı yok. |
| 5. Erişim politikası | `access_type=MOBILE` ve CRM kimliği `MOBILE_ONLY`. | BLOCKED | Hesap özelinde doğrulanamadı. Kaynakta CRM, `MOBILE` kaydını `MOBILE_ONLY` olarak görür ve web girişini reddeder. |
| 6. Bayraklar | `mobile_enabled=true`, `saha_teknisyeni=true`. | BLOCKED | Personel kaydı yok. |
| 7. Parola kaydı | Hash varlığı doğrulanır. | BLOCKED | Personel kaydı yok. Sorgu yalnızca varlık bilgisini döndürecek şekilde yazıldı. |
| 8. İlk parola değişikliği | `must_change_password=true`. | BLOCKED | Personel kaydı yok. Mevcut oluşturma servisi mobil hesaplarda bu bayrağı ayarlar. |
| 9. Yönetici yetkisi | Personelde şirket yöneticisi veya platform rolü bulunmaz. | BLOCKED | Personel kaydı yok. |
| 10. PDD-007-A kapanışı | Belgeler ve oluşturma sonrası testler tamam. | FAIL | Hesap ve test belgeleri mevcut. Oluşturma ve oluşturma sonrası testler bekliyor. |
| 11. CRM rol modeli | Ayrı teknisyen rolü eklenmemiş ve mevcut temsil korunmuş. | PASS | Kuruluşun tek CRM rolü `yonetici`. Kaynak kod, personeli teknisyen bayrağı ve mobil erişim türü ile temsil ediyor. Hesap özelinde 5. ve 6. kontroller bekliyor. |
| 12a. Yönetici temel alanları | Önceki doğrulama ile aynı kimlik, kuruluş ve erişim. | PASS | Kullanıcı ID `1`, kuruluş ID `1`, aktif, `WEB`, `yonetici`, mobil kapalı ve zorunlu parola değişikliği beklemiyor. Önceki PDD-007-A sorgusuyla eşleşti. |
| 12b. Tam değişiklik geçmişi | Tüm yönetici alanlarının tarihsel eşitliği kanıtlanır. | BLOCKED | Tüm alanları kapsayan önceki anlık görüntü bulunmadı. |

[Önceki test hesabı belgesi](11-crm-test-accounts.md) · [Oluşturma test raporu](12-field-personnel-creation-test-results.md)

## Mobil veritabanı

| Tablo | Beklenen | Sayı | Durum |
| --- | ---: | ---: | --- |
| `organizasyonlar` | 0 | 0 | PASS |
| `kullanicilar` | 0 | 0 | PASS |
| `roller` | 2 | 2 | PASS |
| `kullanici_rolleri` | 0 | 0 | PASS |
| `mobil_oturumlar` | 0 | 0 | PASS |
| `mobil_cihazlar` | 0 | 0 | PASS |

Mevcut durumda manuel mobil kullanıcı kaydı bulunmadığı doğrulandı. İki rol `COMPANY_ADMIN` ve `FIELD_PERSONNEL`. Kayıt sayıları geçmişte eklenip silinmiş kayıtları kanıtlamaz.

## Mobil giriş

| Kontrol | Beklenen | Durum | Gerçek sonuç ve yöntem |
| --- | --- | --- | --- |
| Mobile Backend | Yerel `8082` dinleyicisi var. | FAIL | TCP dinleyicisi bulunmadı. |
| CRM Backend | Yerel `8081` dinleyicisi var. | FAIL | TCP dinleyicisi bulunmadı. |
| Entegrasyon ayarları | CRM URL ve servis kimlik bilgisi dolu. | FAIL | Yerel dosyada iki alan da boş. İnceleme ortamında karşılık gelen ortam değişkenleri görülmedi. |
| CRM mobil uçları | `POST /internal/mobile-auth/login` ve `POST /internal/mobile-auth/access` mevcut. | FAIL | İncelenen CRM kaynak ağacında bu uçlar bulunmadı. Canlı HTTP doğrulaması servis kapalı olduğundan BLOCKED. |
| Mevcut backend logları | Giriş isteğinin HTTP sonucu görülür. | PASS | Önceki kontrollü denemelerin `local-start-wrapper.out` ve `local-start-maven.out` dosyalarında 793. satırda `POST /api/auth/login`, 800. satırda `Completed 503 SERVICE_UNAVAILABLE` kaydedilmiş. |
| Kontrollü 503 nedeni | 503'ü üreten koşul belirlenir. | PASS | CRM ayarlarından biri boşsa adaptör istemciyi oluşturmaz ve CRM'e istek çıkmadan Mobile Backend 503 üretir. Bu koşul kontrollü denemelerle ve mevcut yerel ayarla eşleşir. |
| Flutter hata yolu | Mesajın uygulamada hangi aşamada oluştuğu belirlenir. | PASS | API istemcisi 503'ü gösterilen hizmet hatası metnine eşler. Başarısız akışta profil oluşmaz ve başarılı giriş yönlendirmesi tetiklenmez. |
| Bildirilen Flutter denemesi | İstek kendi log kaydıyla eşleştirilir. | BLOCKED | Deneme için istek kimliği veya zaman eşleşmesi yok. Aynı CRM yapılandırma eksikliği olası neden. |
| Yeni uçtan uca giriş | CRM hesabı, servisler ve entegrasyon ile giriş doğrulanır. | NOT RUN | Hesap yok, servisler kapalı ve CRM entegrasyonu yerelde eksik. |

CRM hesabının oluşturulması ve ilk parola değişikliğinin mobil kanalda uygulanması bekliyor. CRM mobil uçları, hizmet bağlantısı ve `FIELD_PERSONNEL` eşlemesi de uçtan uca doğrulama için gerekli. PDD-007-B çalışması geliştirici onayı bekliyor.
