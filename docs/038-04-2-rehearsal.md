# PDD-038.04.2 · 02.01.2027

Neon production yalnız okundu. Yerel DB ve yedeklere erişilmedi. Prova PostgreSQL 18.7 Alpine, ağsız Docker, tmpfs veri dizini ve ayrı rollerle yapıldı. Konteyner kaldırıldı. İndirilen imaj yerel önbellekte kaldı.

## Mobil şema ve baseline

V1–V14 SQL dosyaları boş referans DB’ye sayısal sırayla uygulandı. Referans ve Neon public şemaları aynı pg_dump 18.7 ile -s -n public -O -x --no-comments --no-security-labels --no-tablespaces --no-publications --no-subscriptions kullanılarak çıkarıldı. Satır sonları eşitlendi. -- ile başlayan satırlar ve rastgele restrict/unrestrict belirteçleri çıkarıldı. Kalan metinler ordinal karşılaştırmada birebir eşit.

32 tablo, sütun tipleri, 67 sütun varsayılanı, 32 PK, 37 UNIQUE, 81 FK, 84 CHECK, 252 NOT NULL, 102 indeks, 26 sequence ve 3 trigger dahil DDL eşleşti. Neon’da V2 rol çiftleri 2/2 ve geçmiş tablosu yok. Sahiplik, ACL, sequence sayaçları ve geçmiş veri dönüşümleri bu eşitliğin dışında.

**V14 başlangıç sürümü uygun.** Bu bulgu geçmiş migration çalıştırmalarını kanıtlamaz. Onay sonrası değişiklik olmadığını tekrar kontrol et, geri dönüş noktası doğrula ve [038.04.1](038-04-1-grants.md) sırasıyla yalnız mobilde açık baselineVersion=14 kullan. Flyway çalıştırılmadı.

## Yetki provası

038.04.1 SQL blokları ayrı BEGIN içinde uygulandı. SET LOCAL ROLE ile 33 mobil ve 69 CRM tablo/görünümünün etkin CRUD kapsamı ve dört tablodaki sınırlı sütun izinleri kontrol edildi. Mobilde cihaz ve oturum oluşturma, güncelleme, refresh geçmişi kilitleme ve silme, CRM’de system_monitor_events ekleme, güncelleme ve silme geçti. Her iki rolde yasak INSERT, UPDATE, DELETE örnekleri reddedildi. İlk mobil deneme geçersiz test belirteci uzunluğuyla durdu. Geçerli yapay değerle tekrarlandı.

Üç açık nextval çağrısı geçti. Diğer sequence’lerde USAGE ve tümünde SELECT/UPDATE kapalıydı. İki rolde organizasyonlar identity sequence’ine doğrudan nextval reddedildi. Sayaçlar yalnız geçici ortamda ilerledi. ROLLBACK sonrası iki DB’de yazılabilir tablo sayısı sıfırdı. Neon ve provada karşı DB CONNECT yetkisi yoktu. İzole doğrudan bağlantılar transaction başlamadan reddedildi.

**En az yetki kararı kısmi.** Katalog izinleri taslakla uyumlu. Her backend yolunun her sütuna ihtiyacı kanıtlanmadı. Özellikle mobil_kullanilmis_refresh_tokenlar.oturum_id UPDATE kilitleme için verildiğinde oturum bağlantısı da değiştirilebilir. Geniş tablo UPDATE izinleri ve bu risk ayrıca incelenmeden kalıcı toplu izin verilmemeli. Uygulama entegrasyon testi yapılmadı.

## CRM V36

Özgün dosya CRM deposunda backend/src/main/resources/db/migration/V36__portfolio_import.sql. Neon’da musteriler.aktarim_ref, uq_musteri_aktarim_ref ve portfolio_import yok. Özgün SQL’in izole CRM şemasında çalışması, portfolio_history dahil nesnelerin oluşması ve ROLLBACK sonrası tablonun yokluğu doğrulandı. Production uygulaması ve yeni tabloya SELECT, INSERT ayrı onay gerektirir.
