# PDD-004 – PostgreSQL Veritabanı Kurulumu ve Backend Bağlantısı

## 1. Amaç

ELEVORA Mobile projesinin PDD-003 kapsamında tasarlanan PostgreSQL veritabanının fiziksel olarak oluşturulması, Flyway migration işlemlerinin gerçekleştirilmesi ve Spring Boot backend ile veritabanı bağlantısının sağlanması.

## 2. Mevcut proje bilgileri

- Proje: ELEVORA Mobile
- Proje dizini: `C:\Mobil\ELEVORA Mobile`
- Frontend: Flutter
- Backend: Spring Boot, Java 17
- PostgreSQL sürümü: 17.9
- Veritabanı sunucusu: localhost
- PostgreSQL portu: 5432
- Veritabanı adı: `elevora_mobile_db`
- Veritabanı kullanıcısı: `elevora_mobile_user`
- Schema: public
- Karakter kodlaması: UTF8
- Backend portu: 8082
- Migration yönetimi: Flyway

Veritabanı ve veritabanı kullanıcısı pgAdmin üzerinden oluşturulmuştur. Veritabanı sahipliği ilgili kullanıcıya verilmiştir.

Veritabanı parolası kaynak koduna yazılmayacak, ortam değişkeni üzerinden alınacaktır.

## 3. İncelenecek dosyalar

İşleme başlamadan önce aşağıdaki dosyaları incele:

- `AGENTS.md`
- `README.md`
- `docs/architecture/README.md`
- `prompts/Rules/001-layered-architecture.md`
- `prompts/Rules/002-requirements-analysis.md`
- `prompts/Rules/003-database-design.md`
- `docs/database/` altındaki bütün dokümanlar
- `backend/pom.xml`
- `backend/src/main/resources/application.properties`
- `backend/src/main/resources/application-bootstrap.properties`

## 4. Hazırlanan SQL dosyası

Aşağıdaki migration dosyası proje sahibi tarafından AI desteğiyle hazırlanmış ve proje dizinine eklenmiştir:

`backend/src/main/resources/db/migration/V1__initial_mobile_schema.sql`

Bu dosyayı doğrudan çalıştırmadan önce PDD-003 dokümantasyonuyla karşılaştır.

Beklenen veritabanı yapısı:

- 22 iş ve altyapı tablosu
- 255 sütun
- 22 primary key
- 57 foreign key
- 21 unique kısıtlaması
- 55 check kısıtlaması
- 23 ek indeks

Tablo isimlerini, sütun isimlerini, veri tiplerini, varsayılan değerleri, NULL durumlarını, ilişkileri ve kısıtlamaları kontrol et.

SQL dosyasında PostgreSQL uyumluluğu veya dokümantasyonla tutarsızlık bulunması durumunda bunu raporla. Tasarım değişikliği gerektiren konularda proje sahibinin onayını almadan ilerleme.

## 5. Veritabanı bağlantısı

Spring Boot backend için PostgreSQL bağlantısını yapılandır.

Aşağıdaki ortam değişkenlerini kullan:

- `DB_URL`
- `DB_USERNAME`
- `DB_PASSWORD`

Yerel bağlantı adresi:

`jdbc:postgresql://localhost:5432/elevora_mobile_db`

Veritabanı parolasını application.properties, README, test dosyaları, prompt arşivi veya Git takibindeki herhangi bir dosyaya açık olarak yazma.

Gerekli ortam değişkenleri eksikse kullanıcıya nasıl tanımlayacağını bildir. Parolayı terminal çıktısına veya rapora yazdırma.

Backend portunu 8082 olarak yapılandır.

## 6. Flyway yapılandırması

- Mevcut Maven bağımlılıklarını incele.
- PostgreSQL ve Flyway uyumluluğunu doğrula.
- Gerekli Flyway bağımlılıkları mevcutsa tekrar ekleme.
- Migration konumu olarak `classpath:db/migration` kullan.
- Hibernate otomatik tablo oluşturma ve güncelleme işlemlerini devre dışı bırak.
- Veritabanı şemasının tek oluşturma kaynağı Flyway olsun.
- Migration geçmişi kontrolünü etkin tut.
- Flyway clean işlemini devre dışı bırak.
- Otomatik baseline kullanma.
- SQL dosyasında Flyway transaction yönetimiyle çakışan komutlar bulunup bulunmadığını kontrol et.

Migration çalıştırılmadan önce hedef veritabanının `elevora_mobile_db` olduğunu ve uygulama tablolarının henüz oluşturulmadığını doğrula.

Beklenmeyen mevcut tablolar veya migration geçmişi varsa işlemi durdur ve raporla.

## 7. Veritabanının oluşturulması

Hazırlanan ve doğrulanan V1 migration dosyasını Flyway üzerinden çalıştır.

Mevcut CRM veritabanı olan `crm_system_db` üzerinde hiçbir değişiklik yapma.

Başarılı migration sonrasında:

- 22 tablonun oluşturulduğunu doğrula.
- Sütun sayılarını kontrol et.
- Primary key, foreign key, unique ve check kısıtlamalarını doğrula.
- Ek indeksleri kontrol et.
- Tablo sahipliklerini kontrol et.
- Flyway migration geçmişini doğrula.

`flyway_schema_history` tablosunu 22 uygulama tablosunun dışında değerlendir.

## 8. Güvenlik kuralları

- Backend bağlantısında postgres süper kullanıcısını kullanma.
- Veritabanı parolasını GitHub'a gönderme.
- Tenant kapsamlı bileşik foreign key yapılarını koru.
- CRM kullanıcı parolalarını veya parola hash değerlerini mobil veritabanına kopyalama.
- CRM veritabanına doğrudan iş verisi erişimi oluşturma.
- CRM ve mobil backend arasındaki REST API mimarisini koru.

## 9. Test ve doğrulama

Aşağıdaki kontrolleri gerçekleştir:

1. Mobil veritabanı kullanıcısıyla bağlantı testi.
2. Spring Boot uygulamasının başlatılması.
3. Flyway migration başarı kontrolü.
4. PostgreSQL katalogları üzerinden fiziksel şema doğrulaması.
5. Tenant kapsamlı foreign key kısıtlamalarının doğrulanması.
6. UNIQUE ve CHECK kısıtlamalarının test edilmesi.
7. Uygulama yeniden başlatıldığında migration dosyasının ikinci kez uygulanmadığının doğrulanması.
8. Maven test ve build kontrolleri.

Veri yazan testleri ayrı bir test veritabanında veya geri alınan transaction içinde gerçekleştir. Mevcut CRM veritabanını test amacıyla kullanma.

Gerçekleştirilemeyen testleri başarılı olarak raporlama.

## 10. Dokümantasyon

Aşağıdaki dosyaları oluştur:

- `docs/database/11-database-installation.md`
- `docs/database/12-migration-validation.md`
- `prompts/Rules/004-database-implementation.md`

PDD-004 promptunun orijinal metnini değiştirmeden arşivle.

Ana README ve prompt indeksini güncelle.

Dokümantasyonda pgAdmin üzerinden gerçekleştirilen manuel veritabanı kurulumu, hazırlanan SQL dosyası, Flyway işlemleri, ortam değişkenleri ve test sonuçları açıklansın.

## 11. Kapsam dışı işlemler

Bu aşamada:

- Flutter frontend geliştirmesi yapma.
- Entity ve Repository sınıflarını henüz oluşturma.
- Login ve yetkilendirme modüllerini geliştirme.
- CRM REST API entegrasyonunu gerçekleştirme.
- Örnek şirket veya kullanıcı verileri ekleme.
- Açık tasarım kararlarını izinsiz kesinleştirme.
- Önceki PDD promptlarını değiştirme.
- Git commit veya push işlemi yapma.

## 12. Sonuç raporu

İşlem sonunda Türkçe bir rapor hazırla.

Raporda şu bilgiler yer alsın:

- Oluşturulan ve değiştirilen dosyalar
- SQL dosyası inceleme sonuçları
- PostgreSQL bağlantı durumu
- Flyway migration durumu
- Fiziksel tablo ve sütun sayıları
- Kısıtlama ve indeks sayıları
- Backend çalışma durumu
- Gerçekleştirilen testler ve sonuçları
- Karşılaşılan sorunlar
- Açık kalan tasarım kararları
- PDD-004 tamamlanma durumu

Başarıyla doğrulanmamış hiçbir işlemi tamamlanmış olarak gösterme.