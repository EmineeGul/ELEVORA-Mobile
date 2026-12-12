# PostgreSQL kurulumu ve backend bağlantısı

Proje sahibi pgAdmin üzerinden `elevora_mobile_user` oturum açma rolünü ve bu rolün sahip olduğu `elevora_mobile_db` veritabanını oluşturdu. Yerel sunucu `localhost:5432` adresinde PostgreSQL 17.9 çalıştırır. Veritabanı UTF8, Flyway şeması `public` olarak ayarlandı. Mobil rolün süper kullanıcı olmadığı ve `public` üzerinde `USAGE` ve `CREATE` yetkisi doğrulandı.

Yeni kurulumda ilk backend açılışından önce pgAdmin üzerinden mobil rolle bağlanın ve aşağıdaki sorguları çalıştırın.

```sql
SELECT current_database(), current_user, current_setting('server_encoding');

SELECT n.nspname, c.relname, c.relkind
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname !~ '^pg_' AND n.nspname <> 'information_schema'
ORDER BY 1, 2;
```

İlk sorguda `elevora_mobile_db`, `elevora_mobile_user` ve `UTF8` beklenir. İkinci sorgu ilk kurulumda boş dönmelidir. Beklenmeyen tablo veya migration geçmişi varsa backend’i başlatmadan önce durumu inceleyin.

## PowerShell ile açılış

Proje kökünde aşağıdaki komutları çalıştırın. Parola, giriş sırasında maskelenir ve Java sürecine ortam değişkeniyle aktarılır.

```powershell
$env:DB_URL = 'jdbc:postgresql://localhost:5432/elevora_mobile_db'
$env:DB_USERNAME = 'elevora_mobile_user'
$dbPassword = Read-Host 'Mobil PostgreSQL parolası' -AsSecureString
$env:DB_PASSWORD = [System.Net.NetworkCredential]::new('', $dbPassword).Password
Remove-Variable dbPassword
try {
    mvn -f backend/pom.xml spring-boot:run
} finally {
    Remove-Item Env:DB_PASSWORD -ErrorAction SilentlyContinue
}
```

Backend 8082 portunu kullanır. Flyway, proje sahibinin hazırladığı `classpath:db/migration/V1__initial_mobile_schema.sql` dosyasını ilk açılışta uygular ve sonucu `public.flyway_schema_history` tablosuna yazar. Yeniden başlatmada geçmiş ve checksum doğrulanır. Flyway clean, otomatik baseline, Hibernate DDL ve Spring SQL başlatma kapalıdır.

`bootstrap` profili veritabanısız açılış için açıkça seçilebilir. Maven bağlam testi bu profili kullanır. PostgreSQL’e bağlı açılışta normal profil kullanılır. [Migration doğrulama sonuçları](12-migration-validation.md)
