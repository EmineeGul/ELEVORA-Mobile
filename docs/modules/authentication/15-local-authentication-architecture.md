# Yerel kimlik doğrulama mimarisi

`AuthServiceImpl` cihaz, oturum ve token akışını yönetir. `MobileIdentityProvider` kimlik ve güncel erişim kontrolünü soyutlar. Varsayılan `LocalMobileIdentityProvider` e-postayı mobil veritabanında arar, BCrypt doğrular ve aktif kullanıcı, aktif kuruluş ile kuruluş kapsamındaki rol atamasını kontrol eder. E-posta araması yalnızca yerel kimlik bilgisi bulunan hesapları kapsar. CRM adaptörü gelecekteki değerlendirme için kaynakta tutulur.

Bir kullanıcının girişleri, cihaz kaydında eşzamanlı eklemeleri önlemek için PostgreSQL kullanıcı satırı kilidiyle sıralanır. Refresh rotasyonu mevcut oturum satırı kilidiyle yürütülür. Korumalı istekler oturumu, güncel kullanıcı ve kuruluş durumunu, cihazı ve rolü denetler. Eski role ait access token reddedilir. Geçerli refresh token, aktif hesabın güncel rolüyle yeni token alabilir. Mevcut hız sınırlaması, JWT süreleri ve refresh token saklama mekanizması korunur.

Dört REST ucu ve temel Flutter veri yapısı korunur. `crmUserId` yerel bir hesap için `null` olabilir. Flutter soğuk başlangıçta giriş formunu açar. Başarılı girişten dönen rol, saha personelini ana sayfaya ve yöneticiyi mevcut oturum doğrulama ekranına yönlendirir. [PDD-006-R01 sonuçları](18-login-and-session-behavior-revision.md)

V3 yalnızca kuruluş ve kullanıcı kimlik doğrulama alanlarını değiştirir. Yerel hesaplarda benzersizlik, normalize edilmiş e-posta için kısmi indeksle sağlanır. Tenant foreign key'leri ve 22 tablo korunur. [Veri sözlüğü](../../database/03-data-dictionary.md) · [ERD](../../database/05-database-erd.md) · [Kısıtlar](../../database/06-constraints-and-indexes.md)
