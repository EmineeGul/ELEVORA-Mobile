# Yerel test hesapları

Her iki test hesabı mobil veritabanında aynı yerel **CRM JWT Test Organization** kuruluşuna aittir. CRM eşlemesi alanları boş bırakılır. Adresler yerel test kimliğidir.

| E-posta | Rol | Profil |
| --- | --- | --- |
| jwt-test@crm.example.invalid | `COMPANY_ADMIN` | ELEVORA Test Yöneticisi |
| aycrmjwttestorganization@gmail.com | `FIELD_PERSONNEL` | Ahmet Yılmaz, Saha Teknisyeni |

Geliştirme veritabanında yerel kuruluş ID `1`, yönetici kullanıcı ID `1` ve saha personeli kullanıcı ID `2` olarak oluşturuldu. [Gerçek giriş doğrulaması](17-local-authentication-test-results.md)

Yerel PostgreSQL çalışırken `backend` dizininde paketi oluşturun ve tek seferlik profili etkileşimli terminalden çalıştırın.

```powershell
.\mvnw.cmd -DskipTests package
java -jar target/elevora-mobile-0.0.1-SNAPSHOT.jar --spring.profiles.active=local-provision
```

Komut, iki parolayı ve teyitlerini maskeli olarak alır. En az 8 karakter ve en çok 72 UTF-8 bayt kullanın. Hesaplar bir işlem içinde oluşturulur. Komut tekrar çalıştırıldığında eşleşen mevcut hesaplar korunur, parolaları yenilenmez. Çakışan e-posta veya rol tespit edildiğinde işlem geri alınır. Normal başlangıçta test hesapları oluşturulmaz.
