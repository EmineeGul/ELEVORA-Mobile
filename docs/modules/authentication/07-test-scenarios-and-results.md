# Test senaryoları ve sonuçları

PDD-005 testleri PostgreSQL 17.9 üzerinde yalıtılmış `elevora_auth_test` veritabanı ve kontrollü CRM mock istemcisiyle çalıştırıldı. Hibernate şema doğrulaması etkinleştirildi. Entegrasyon sınıfı her senaryodan önce yalnızca test veritabanındaki kimlik kayıtlarını temizler.

| PDD-005 §14 | Doğrulama | Sonuç |
| --- | --- | --- |
| 1–2, 8 | İki rolün girişleri ve güncel profil erişimi | Başarılı |
| 3–7, 18 | Hatalı parola, pasif hesap, askıdaki şirket, mobil erişim reddi, Super Admin, CRM kesintisi | Başarılı |
| 9–10 | Eksik, imzası bozulmuş veya süresi dolmuş JWT. Ayrıca geçerli imzalı yanlış issuer/audience | Başarılı |
| 11–13, 19 | Rotasyon, eski refresh reddi, cihaz bazlı logout, aynı tokenla eşzamanlı iki istekte tek başarı | Başarılı |
| 14–17 | Method security, alan yetkisi, tenant izolasyonu, sahte tenant/rol giriş alanlarının sonuç üzerindeki etkisizliği | Başarılı |
| 20 | Parola sütunu bulunmaması ve PostgreSQL'de yalnız refresh özeti saklanması | Başarılı |
| Ek | Geçersiz gövde 400, giriş kotası 429, CRM oturum sürümü ve rol değişimi, imzalama anahtarı ve token biçimi | Başarılı |

Maven `verify` çalıştırmasında 17 test geçti. Bu sayı 13 test veritabanı ve CRM mock entegrasyon testi, 3 JWT birim testi ve 1 bootstrap testi içerir. Flyway yalıtılmış örnekte V1 ve V2'yi uyguladı ve doğruladı. Katalog sorgusu 22 uygulama tablosu ve iki sabit rolü doğruladı. Aynı örnekte SCRAM-SHA-256 ile parolasız bağlantı reddedildi ve geçici parola ile bağlantı başarılı oldu. Paketleme sonucunda çalıştırılabilir JAR üretildi.

## Dosya envanteri

| Alan | Oluşturulan veya güncellenen dosyalar |
| --- | --- |
| API ve servis | `AuthController.java`, `AuthService.java`, `AuthServiceImpl.java`, `LoginRequest.java`, `RefreshRequest.java`, `ProfileResponse.java`, `TokenResponse.java`, `ProfileMapper.java` |
| CRM | `CrmAuthenticationClient.java`, `RestCrmAuthenticationClient.java`, `CrmIdentityValidator.java` |
| Güvenlik ve hatalar | `MobileSecurityConfig.java`, `AuthProperties.java`, `AccessIdentity.java`, `BearerAuthenticationFilter.java`, `LoginRateLimiter.java`, `MobilePermissions.java`, `TenantContext.java`, `TokenService.java`, `MobileRole.java`, `ApiErrors.java`, `AuthFailure.java` |
| Kalıcılık | [Altı Entity ve Repository](02-authentication-architecture.md), `V2__seed_mobile_roles.sql` |
| Çalışma ayarları | `application.properties`, `application-bootstrap.properties` |
| Test | `AuthenticationIntegrationTests.java`, `TokenServiceTests.java` |
| Dokümantasyon | `docs/modules/authentication/` altındaki yedi belge, PDD-005 arşivi, ana README, prompt indeksi, fonksiyonel gereksinimler, rol ve izinler, gereksinim izlenebilirliği |

## Yeniden çalıştırma

Yerel ve yalıtılmış `elevora_auth_test` veritabanı oluşturulur. `AUTH_TEST_DB_URL`, `AUTH_TEST_DB_USER` ve `AUTH_TEST_DB_PASSWORD` test sürecinin ortamına verilir. `backend` dizininde `mvn verify` çalıştırılır. `AUTH_TEST_DB_URL` tanımsızsa entegrasyon sınıfı atlanır.

## Açık doğrulama

Gerçek CRM entegrasyon testi çalıştırılmadı. Mobil login ve erişim uçları CRM'de sağlanıp rol eşlemeleri ve sürüm artışı doğrulandığında iki rolle uçtan uca test gerekir. Kullanıcı kayıt/davet süreci, Flutter yönlendirmesi ve adminin kendi tamamladığı işi onaylama kuralı açık kapsamdır.

[CRM sözleşmesi](05-crm-authentication-contract.md) · [PDD-005 kabul ölçütleri](../../prompts/005-authentication-authorization-backend.md)
