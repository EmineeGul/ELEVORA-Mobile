# V1 migration doğrulaması

12 Aralık 2026 tarihinde yerel PostgreSQL 17.9 sunucusunda `elevora_mobile_db` ve `elevora_mobile_user` kullanıldı. Hedef veritabanı UTF8 kodlamalıydı. Ön kontrolde kullanıcı şemalarında ilişki ve Flyway geçmişi bulunmadı.

V1 dosyası PDD-003 ile karşılaştırıldı. Tablo ve sütun adları, veri tipleri, varsayılanlar, NULL ve identity tanımları eşleşti. PK ve UNIQUE anahtarları, FK kaynak ve hedef alanları, CHECK ifadeleri, indeks sütunları ve kısmi indeks koşulları eşleşti. SQL yalnızca `CREATE TABLE`, `ALTER TABLE` ve `CREATE INDEX` komutları içeriyor. Transaction yönetimini Flyway gerçekleştirdi. V1 dosyası değişiklik gerektirmedi.

## Fiziksel şema

| Öğe | Beklenen | PostgreSQL kataloğu |
| --- | ---: | ---: |
| Uygulama tablosu | 22 | 22 |
| Uygulama sütunu | 255 | 255 |
| PRIMARY KEY | 22 | 22 |
| FOREIGN KEY | 57 | 57 |
| UNIQUE | 21 | 21 |
| CHECK | 55 | 55 |
| Ek indeks | 23 | 23 |

Sayımda `pg_class`, `pg_attribute`, `pg_constraint` ve `pg_index` kullanıldı. Ek indeks sayımı PK ve UNIQUE indekslerini dışarıda tutar. 57 FK’nin 36’sı bileşik. Tüm FK’ler doğrulanmış ve `MATCH SIMPLE`, `ON DELETE RESTRICT`, `ON UPDATE RESTRICT` ayarlarına sahip. 22 uygulama tablosunun ve ayrı sayılan `public.flyway_schema_history` tablosunun sahibi `elevora_mobile_user`.

Flyway geçmişinde `installed_rank=1`, `version=1`, `script=V1__initial_mobile_schema.sql`, `checksum=-171034513`, `installed_by=elevora_mobile_user` ve `success=true` değerleriyle tek kayıt doğrulandı.

## Test sonuçları

| Kontrol | Sonuç |
| --- | --- |
| Mobil rolle bağlantı | `psql` ve Spring Boot JDBC bağlantısı başarılı. Yerel sunucu doğrulama oturumunda parola istemeden bağlantıyı kabul etti. Parola zorunlu bağlantı senaryosu ayrıca çalıştırılmadı. |
| İlk Spring Boot açılışı | Flyway V1’i uyguladı ve Tomcat 8082’de başladı. |
| İkinci Spring Boot açılışı | Flyway V1’i doğruladı ve yeni migration uygulamadı. Tomcat 8082’de başladı. Doğrulama süreçleri kapatıldı. |
| Tenant FK | Aynı organizasyonda kullanıcı-rol eşlemesi kabul edildi. Kuruluşlar arası eşlemeyi `fk_kr_3`, SQLSTATE `23503` ile reddetti. |
| UNIQUE | Yinelenen CRM organizasyon kimliğini `uq_org_1`, SQLSTATE `23505` ile reddetti. |
| CHECK | Geçersiz rol kodunu `ck_rol_1`, SQLSTATE `23514` ile reddetti. |
| Maven test ve build | `verify` başarılı. `bootstrap` profilinde 1 test geçti, 0 hata ve 0 atlama kaydedildi. Çalıştırılabilir JAR paketlendi. |

Veri yazan testlerin transaction’ı geri alındı. Sonrasında testte kullanılan dört tabloda satır sayısı 0 olarak doğrulandı. Spring Boot 4.0.10, Flyway 11.14.1 ve PostgreSQL JDBC 42.7.14 birlikte çalıştı. İlk Maven denemesinde yerel önbellek erişimi ve ağ erişimi sorunları görüldü. Mevcut Maven önbelleği açıkça belirtilerek `verify` çevrimdışı tamamlandı.

PDD-004 kurulum ve doğrulaması tamamlandı. Kimlik, form ve onay modeli, entegrasyon, bildirim, çevrimdışı çalışma ve saklama dahil önceki tasarım kararları kendi listesinde açık kalır. [Açık tasarım kararları](10-open-design-decisions.md)
