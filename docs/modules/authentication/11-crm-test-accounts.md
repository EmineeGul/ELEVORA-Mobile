# PDD-007-A CRM test hesapları

## Güncel durum

Ahmet Yılmaz, PDD-007-A-R01 kapsamında mevcut CRM personel API'siyle oluşturuldu. Kullanıcı ID `5`, kuruluş ID `1`. Hesap aktif, fiziksel erişim türü `MOBILE`, CRM kimliği `MOBILE_ONLY`, mobil erişim ve saha teknisyeni bayrağı açık. CRM web girişi reddediliyor ve ilk parola değişikliği bekliyor. Hedef mobil rol `FIELD_PERSONNEL`. [Oluşturma ve test sonuçları](14-field-personnel-creation-revision-results.md)

## İlk PDD-007-A kaydı

Ahmet Yılmaz hesabı, ELEVORA Mobile saha personeli erişiminin daha sonra gerçek CRM kimlik doğrulamasıyla sınanması için planlandı. Bu aşamada hesap oluşturulmadı.

| Hesap | CRM yetkisi | Erişim | Hedef mobil rol |
| --- | --- | --- | --- |
| `jwt-test@crm.example.invalid` | `yonetici`, kullanıcı ID `1` | Mevcut aktif CRM web hesabı | Bu aşamada test edilmedi |
| `aycrmjwttestorganization@gmail.com` | Servisin öngördüğü `MOBILE_ONLY` kimliği ve `saha_teknisyeni=true` | Hedef `MOBILE`, aktif hesap ve açık mobil erişim | `FIELD_PERSONNEL` |

Canlı CRM veritabanında mevcut yönetici, aktif **CRM JWT Test Organization** (ID `1`) ile eşleşti. Hedef e-posta hem giriş hem personel e-postası olarak kontrol edildi ve kayıt bulunmadı. Ad ve soyadın ilk harfleri, şirket adının boşluk ve özel karakterlerden arındırılmış küçük harfli biçimiyle birleştirilir ve sonuna `@gmail.com` eklenir. Adres yerel test verisidir.

## Mevcut oluşturma yolu

`POST /api/company/settings/personnel` isteği, yetkili şirket yöneticisinin oturumundan kuruluş kimliğini alır ve `CompanyPersonnelService.create` işlemini çağırır. İstenen unvan **Saha Teknisyeni**, uzmanlık **Asansör Bakım ve Teknik Servis**. Servis ad, soyad, unvan, teknisyen ve aktiflik bayrakları ile mobil giriş e-postası, parola/teyit ve mobil erişim bayrağını gerektirir. Profil e-postası, telefon ve işe başlama tarihi isteğe bağlıdır.

Servis `kullanicilar` tablosunda `personel_eposta`, `personel_unvan`, `personel_uzmanlik`, `aktif_mi`, `access_type`, `mobile_enabled` ve `saha_teknisyeni` alanlarını kullanır. Bu akış `kullanici_rolleri` satırı atamaz. Canlı kuruluşta `roller` tablosunda yalnızca `yonetici` bulundu. Ayrı teknisyen rolü gerekip gerekmediği açıklığa kavuşana kadar hesap oluşturma bekliyor.

CRM, girilen parolayı mevcut `PasswordRules` ve BCrypt `PasswordEncoder` ile işler, ardından `must_change_password=true` ayarlar. Başlangıç parolası yerel maskeli çalışma zamanı girdisinden alınmalıdır. Web girişi `MOBILE_ONLY` için reddedilir. Gerçek mobil giriş için CRM mobil kimlik uçları, `FIELD_PERSONNEL` eşlemesi ve zorunlu ilk parola değişikliğini uygulayan akış gerekir. İlk giriş davranışı henüz test edilmedi. [CRM sözleşmesi](05-crm-authentication-contract.md) · [Test sonuçları](12-field-personnel-creation-test-results.md)
