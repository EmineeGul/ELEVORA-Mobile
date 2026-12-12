# PDD-007-A saha personeli oluşturma test sonuçları

CRM ve mobil PostgreSQL kontrolleri salt okunur işlemlerle yürütüldü. Kontrol sırasında PostgreSQL `5432` portunda dinliyordu. CRM ve mobil backend için `8081` ve `8082` portlarında dinleyici görülmedi.

| Test | Durum | Gözlem |
| --- | --- | --- |
| TC-007A-01 | Çalıştırılmadı | Hesap oluşturulmadı. |
| TC-007A-02 | Ön kontrol | Mevcut yönetici ID `1`, hedef kuruluş ID `1` ile eşleşti. Personel bağlantısı henüz yok. |
| TC-007A-03 | Ön kontrol | Hedef e-posta iki e-posta alanında da bulunmadı. Oluşturma sonrası tek kayıt kontrolü bekliyor. |
| TC-007A-04 | Kaynak incelemesi | Servis `MOBILE` ve `mobile_enabled=true` değerlerini destekliyor. |
| TC-007A-05 | Kaynak incelemesi | Servis `saha_teknisyeni` bayrağını kaydediyor. |
| TC-007A-06 | Kaynak incelemesi | Oluşturma servisi yönetici veya platform rolü atamıyor. |
| TC-007A-07 | Kaynak incelemesi | Parola kuralları ve BCrypt kullanımı görüldü. Hesaba özel doğrulama bekliyor. |
| TC-007A-08 | Ön kontrol | Yönetici aktif, `WEB` erişimli ve `yonetici` rolünde. İşlem sırasında CRM verisine yazılmadı. Oluşturma sonrası karşılaştırma bekliyor. |
| TC-007A-09 | Şema ve kaynak incelemesi | Servis kuruluş kimliğini JWT'den alıyor. Canlı şemadaki bileşik yabancı anahtarlar rol atamalarının kuruluşla eşleşmesini sağlıyor. Personel kaydı üzerinde izolasyon testi bekliyor. |
| TC-007A-10 | Salt okunur doğrulandı | Mobil `kullanicilar` tablosunda 0 kayıt görüldü. Bu çalışma mobil veritabanına manuel veri yazmadı. |
| TC-007A-11 | Kaynak incelemesi | CRM giriş denetleyicisi `MOBILE_ONLY` için HTTP 403 döndürüyor. Canlı giriş testi bekliyor. |
| TC-007A-12 | Şema ve kaynak incelemesi | Canlı veritabanında kırpılmış ve küçük harfe çevrilmiş giriş e-postasında genel benzersizlik indeksi var. Servis çakışmayı HTTP 409 olarak bildiriyor. Tekrar oluşturma testi bekliyor. |

Gerçek mobil giriş çalıştırılmadı. CRM mobil kimlik uçları ve zorunlu ilk parola değişikliği akışı doğrulanmadan uçtan uca giriş sonucu verilemez.

## Dosyalar

- [Resmî PDD promptu](../../prompts/007-A-crm-field-personnel-creation.md)
- [Test hesapları](11-crm-test-accounts.md)
- [Bu test raporu](12-field-personnel-creation-test-results.md)
- [Ana README](../../../README.md)
- [Prompt indeksi](../../prompts/README.md)
- [Gereksinim izlenebilirliği](../../07-requirements-traceability.md)
