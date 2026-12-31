PDD-005-R01 – Spring Boot Yapılandırma Kontrolü ve Düzeltmesi



PDD-005 kapsamında geliştirilen authentication ve authorization altyapısını koruyarak aşağıdaki kontrolleri gerçekleştir.

1. `backend/src/main/resources/application.properties` dosyasını incele.
2. `spring.autoconfigure.exclude` anahtarının birden fazla kez tanımlanması durumunu kontrol et. Mükerrer tanımları kaldır. Birden fazla exclusion gerçekten gerekliyse Spring Boot tarafından desteklenen tek bir property tanımı kullan.
3. Exclude edilen sınıfların Spring Boot 4.0.10 sürümüyle uyumlu ve mevcut bağımlılıklar içerisinde erişilebilir olduğunu doğrula. Gereksiz exclusion tanımlarını kaldır.
4. `mobile.auth.*` özel yapılandırma alanlarının ilgili ConfigurationProperties sınıfıyla doğru şekilde eşleştirildiğini kontrol et.
5. Sarı uyarıların IDE kaynaklı metadata eksikliğinden mi yoksa gerçek yapılandırma probleminden mi kaynaklandığını belirle. Gerekliyse Spring Boot configuration processor desteğini ekle.
6. JWT anahtarı, CRM servis token'ı ve veritabanı parolası için güvensiz varsayılan değerler oluşturma.
7. Maven verify işlemini tekrar gerçekleştir. Uygun test yapılandırmasıyla Spring Boot uygulamasının başlatılabildiğini doğrula.
8. Mevcut 17 testin sonuçlarını tekrar raporla.
9. Yapılan düzeltmeleri ve gerekçelerini `prompts/Testing/005-R01-configuration-validation.md` dosyasında arşivle ve prompt indeksini güncelle.
10. Orijinal PDD-005 promptunu değiştirme.

Flutter frontend, CRM kaynak kodu, mevcut veritabanı şeması ve iş modülleri üzerinde değişiklik yapma.



Git commit veya push gerçekleştirme.



Sonuç raporunda uyarıların nedenlerini, değiştirilen dosyaları, test sonuçlarını ve uygulamanın başlatılma durumunu belirt.

---

## Uygulama kaydı

`application.properties` ana profilinde aynı `spring.autoconfigure.exclude` anahtarı iki kez yer alıyordu. Tek tanım bırakıldı. `UserDetailsServiceAutoConfiguration` varsayılan bellek içi kullanıcıyı ve üretilen parolayı engellemek için hariç tutulur. Veri kaynağı gerektirmeyen `bootstrap` profili, `DataSourceAutoConfiguration` sınıfını ve aynı güvenlik sınıfını virgülle ayrılmış tek bir listede hariç tutar. Profil listesi ana listenin yerini aldığı için güvenlik sınıfı her iki listede yer alır. Sınıflar, sırasıyla `spring-boot-security` ve `spring-boot-jdbc` 4.0.10 JAR dosyalarında doğrulandı.

`jwt-key`, `access-ttl`, `refresh-ttl`, `crm-base-url` ve `crm-service-token` alanları artık tek `AuthProperties` kaydına bağlanır. Son iki değer daha önce CRM adaptöründe `@Value` üzerinden okunuyordu. Eksik Spring Boot metadata’sı IDE’nin özel alanları tanımasını engelliyordu. Beş alanı tanımlayan `META-INF/spring-configuration-metadata.json` eklendi. Bu sınırlı alan kümesi için ek annotation processor bağımlılığına gerek kalmadı. IDE’nin açık oturumundaki uyarı görünümü ayrıca gözlemlenmedi.

JWT anahtarı eksik olduğunda normal profil başlatılamaz. CRM ayarları eksikse giriş CRM erişim hatasıyla reddedilir. Veritabanı parolası ortamdan sağlanır. Token birim testi, genişletilen yapılandırma kaydını kullanır.

| Dosya | Değişiklik |
| --- | --- |
| `backend/src/main/resources/application.properties` | Mükerrer exclusion giderildi. |
| `AuthProperties.java` ve `RestCrmAuthenticationClient.java` | CRM ayarları tür güvenli property bağlamasına taşındı. |
| `backend/src/main/resources/META-INF/spring-configuration-metadata.json` | Beş özel ayarın IDE metadata’sı eklendi. |
| `TokenServiceTests.java` | Test yapılandırması yeni record alanlarına uyarlandı. |
| `prompts/Testing/005-R01-configuration-validation.md` ve `prompts/README.md` | Revizyon ve arşiv indeksi. |

## Doğrulama sonuçları

Spring Boot 4.0.10 ve Java 17 ile Maven `verify` başarılı oldu. Yalıtılmış PostgreSQL 17.9 örneğinde 13 CRM mock entegrasyon testi, 3 JWT birim testi ve 1 `bootstrap` testi geçti. Toplam 17 testte hata, başarısızlık veya atlama olmadı.

Paketlenen JAR'ın `META-INF` dizininde metadata doğrulandı. JAR normal profilde yerel test veritabanı ve çalışma anında üretilen JWT anahtarıyla `127.0.0.1:18082` adresinde başlatıldı. Token olmadan `GET /api/auth/me` 401, CRM ayarları eksikken `POST /api/auth/login` 503 döndürdü. Gerçek CRM entegrasyonu bu revizyonda test edilmedi.

Orijinal PDD-005 arşivinin SHA-256 özeti revizyon öncesiyle eşleşir.
