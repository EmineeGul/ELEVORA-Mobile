# Flyway migration doğrulaması

## PDD-020 doğrulaması

PDD-020 incelemesinde yerel elevora_mobile_db salt okunur sorgulandı. V9 ve V10 başarılıydı. Flyway sağlama toplamları sırasıyla 61003816 ve 340572244 olup kaynak dosyalarla eşleşti. Aşağıdaki V8 kaydı önceki PDD-019 kontrolünün tarihsel sonucudur.

PDD-020 kapsamında yerel migration uygulanmadı, V1–V10 dosyaları değiştirilmedi ve V11 oluşturulmadı. İzole PostgreSQL 17 üzerinde boş şemaya V1–V10 ve ayrı V8 şemasına V9–V10 uygulandı. [Test sonuçları](../modules/task-approval-history/08-test-results.md)

## V10 teslim kayıtları

19 Aralık 2026 tarihinde izole PostgreSQL 17 üzerinde boş şemaya V1–V10 uygulandı. Flyway geçmişinde on başarılı kayıt görüldü. Ayrı veritabanında V8 oluşturuldu, tamamlanmış sentetik görev eklendi ve V9 ile V10 uygulandı. validate başarılıydı. Tekrar çalıştırmada sıfır migration uygulandı. Görev durumu, süre ve musteri_imzalari tablo kimliği korundu.

Katalog sorgusunda 6 CHECK, 6 FK, 1 PK, 1 UNIQUE doğrulanmış durumdaydı. Yedi indeks içinde ux_imza_aktif, ux_imza_dosya, ux_imza_tekrar ve ix_imza_rapor birer kez yer aldı. [Test koşulları](../modules/customer-signature-delivery/08-test-results.md)

Yerel elevora_mobile_db salt okunur kontrolde V8 idi. V9 ve V10 ayrı onay bekliyor.

## V9 ek doğrulaması

19 Aralık 2026 tarihinde geçici PostgreSQL 17 elevora_auth_test üzerinde Maven verify ile V1–V9 uygulandı. flyway_schema_history son satırı 9 ve success=true döndürdü. Test kümesi kapatıldı. V1–V8 değişmedi. Yerel elevora_mobile_db üzerinde V9 çalıştırılmadı. [Testler](../modules/operation-summary-report/08-test-results.md)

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

## V4 Bakım İşlemi

V4, formun CRM bakım kimliğini nullable yaptı. Form taslak verisi ve yazma sürümü, madde bazında Uygulanamaz izni ve cevap ayrıntısı alanları eklendi. V1–V3 dosyaları ve mevcut anahtarlar korundu. V1–V4 yeni bir izole PostgreSQL 17 kümesinde entegrasyon testlerinde çalıştı. Yerel `elevora_mobile_db` Flyway geçmişinde sürüm 4 için `success=true` doğrulandı. Yerel test görevi ayrı betikle eklendi. [Bakım veritabanı eşlemesi](../modules/maintenance/05-maintenance-database-mapping.md)

## V5 Arıza ve Servis İşlemi

V5, yerel görev ve arıza formuna boş CRM kimliği izni, arıza taslak sütunları ve üç durumlu güvenlik sınıflandırması ekledi. V1–V5 izole PostgreSQL 17 üzerinde doğrulandı. Yerel `elevora_mobile_db` Flyway geçmişinde sürüm 5 başarıyla uygulandı. İki örnek görev aynı betik ikinci kez çalıştırıldığında çoğalmadı. [Arıza ve servis veritabanı eşlemesi](../modules/fault-service/05-fault-service-database-mapping.md)

## 15 Aralık 2026 · PDD-015

PostgreSQL 17 üzerinde boş izole kümelerle V1–V6 ve V1–V7 zincirleri sınandı. Yerel elevora_mobile_db için Flyway migrate ve validate sırasıyla V5 → V6 → V7 geçti. Önceki migration dosyalarına dokunulmadı.

| public ölçümü | V5 | V6 | V7 |
|---|---:|---:|---:|
| Tablo ve görünüm | 23 | 25 | 32 |
| İndeks | 69 | 77 | 91 |
| information_schema.table_constraints | 351 | 381 | 458 |
| Görev | 3 | 3 | 3 |
| Fotoğraf ve kullanım | 0 | 0 | 0 |

Yerel katalog iki çalıştırmada da altı kayıt içerdi. Betik otomatik migration zincirinin dışındadır.
