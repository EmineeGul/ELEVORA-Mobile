# PDD-007-A-R01 saha personeli oluşturma sonuçları

12 Aralık 2026. CRM yerel 8081 portunda çalıştırıldı ve sağlık ucu HTTP 200 döndürdü. Kullanıcının onayladığı normal yönetici girişi ve personel parolası maskeli yerel girdiden alındı. CRM'de yönetici rolü, giriş yanıtındaki hesap ve kuruluş kimliği ve yetkili personel API erişimi kontrol edildi. Hesap mevcut `POST /api/company/settings/personnel` üzerinden oluşturuldu. Veritabanı doğrulama sorguları salt okunur çalıştırıldı.

| Alan | Doğrulanan değer |
| --- | --- |
| Personel | Ahmet Yılmaz, kullanıcı ID `5` |
| E-posta | aycrmjwttestorganization@gmail.com |
| Organizasyon | CRM JWT Test Organization, ID `1` |
| Unvan ve uzmanlık | Saha Teknisyeni, Asansör Bakım ve Teknik Servis |
| Hesap ve erişim | Aktif, `access_type=MOBILE`, `mobile_enabled=true`, CRM kimliği `MOBILE_ONLY` |
| Teknisyen ve yetki | `saha_teknisyeni=true`, kuruluş rol ataması yok, platform rolü yok |
| Parola durumu | Parola kaydı mevcut, `must_change_password=true` |
| Hedef mobil rol | `FIELD_PERSONNEL`, gerçek CRM mobil entegrasyonu üzerinden henüz doğrulanmadı |

| Test | Durum | Beklenen ve gözlenen sonuç |
| --- | --- | --- |
| TC-007A-01 | PASS | Oluşturma API'si HTTP 201 döndürdü ve CRM'de ID `5` okundu. |
| TC-007A-02 | PASS | Personel ve yönetici aynı kuruluş ID `1` altında. |
| TC-007A-03 | PASS | Giriş ve personel e-postası sorgusunda tek hesap bulundu. |
| TC-007A-04 | PASS | Hesap aktif, erişim `MOBILE` ve mobil bayrağı açık. |
| TC-007A-05 | PASS | Saha teknisyeni bayrağı açık. |
| TC-007A-06 | PASS | Platform rolü ve kuruluş rol ataması yok. Kuruluştaki mevcut tek rol `yonetici`. |
| TC-007A-07 | PASS | CRM BCrypt doğrulamasından sonra web girişi mobil hesaba özgü HTTP 403 yanıtını verdi. Veritabanında parola alanının yalnızca doluluk durumu kontrol edildi. |
| TC-007A-08 | PASS | Yönetici rol atamaları ve son giriş zamanı dışındaki kullanıcı alanları otomatik karşılaştırmada eşleşti. Yönetici işlem sonrasında personel API'sinden HTTP 200 aldı. Normal giriş sırasında son giriş zamanı onay doğrultusunda güncellendi. |
| TC-007A-09 | PASS | Tenant kapsamı yetkili yönetici oturumundan belirlendi. Hesap doğru kuruluşta doğrulandı. Senaryonun kapsamı hesap bağlantısıydı. |
| TC-007A-10 | PASS | Mobil organizasyon, kullanıcı, rol atama, oturum ve cihaz tabloları boş. |
| TC-007A-11 | PASS | CRM web girişi `MOBILE_ONLY` hesabı için HTTP 403 ve mobil uygulamaya özgü ret mesajı döndürdü. |
| TC-007A-12 | PASS | Tekrarlanan oluşturma isteği HTTP 409 döndürdü. Son sorgu tek kayıt gösterdi. |

İlk mobil parola değişikliği bekliyor. CRM mobil kimlik uçları ve ilk parola değişikliği akışı hazır olmadığı için gerçek mobil giriş çalıştırılmadı. PDD-007-B geliştiricinin onayını bekliyor.

[Revizyon promptu](../../prompts/007-A-R01-field-personnel-creation-completion.md) · [Test hesapları](11-crm-test-accounts.md) · [İlk oluşturma raporu](12-field-personnel-creation-test-results.md) · [Geçmiş V01 doğrulaması](13-field-personnel-verification-results.md)
