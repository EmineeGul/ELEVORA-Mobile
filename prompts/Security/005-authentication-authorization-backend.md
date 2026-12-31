# PDD-005 – Kimlik Doğrulama ve Yetkilendirme Backend Geliştirmesi

## 1. Amaç ve kapsam

ELEVORA Mobile uygulamasının Spring Boot backend tarafında güvenli, çok kullanıcılı, çok kiracılı (multi-tenant) ve rol bazlı kimlik doğrulama ve yetkilendirme altyapısının geliştirilmesi.

Bu aşama yalnızca backend geliştirmesini kapsar. Flutter frontend üzerinde hiçbir değişiklik yapılmayacaktır. Mobil ekran tasarımları sonraki PDD aşamasında proje sahibi tarafından sağlanacaktır.

## 2. Mevcut teknik altyapı

- Proje: ELEVORA Mobile
- Proje dizini: `C:\Mobil\ELEVORA Mobile`
- Backend: Spring Boot 4.0.10
- Java: 17
- Build aracı: Maven
- Veritabanı: PostgreSQL 17.9
- Veritabanı adı: `elevora_mobile_db`
- Veritabanı kullanıcısı: `elevora_mobile_user`
- Backend portu: 8082
- Migration yönetimi: Flyway
- Ana Java paketi: `com.elevora.mobile`
- CRM Backend portu: 8081
- CRM ve Mobile backend uygulamaları birbirinden bağımsızdır.
- CRM ve Mobile veritabanları birbirinden bağımsızdır.
- Sistemler arasında REST API üzerinden iletişim kurulacaktır.

PDD-004 kapsamında oluşturulan 22 uygulama tablosu ve mevcut V1 migration dosyası korunacaktır.

## 3. İncelenecek dokümanlar

Geliştirmeye başlamadan önce aşağıdaki dosyaları incele:

- `AGENTS.md`
- `README.md`
- `docs/architecture/README.md`
- `docs/02-functional-requirements.md`
- `docs/03-non-functional-requirements.md`
- `docs/04-data-requirements.md`
- `docs/05-business-rules.md`
- `docs/06-user-roles-and-permissions.md`
- `docs/07-requirements-traceability.md`
- `docs/08-crm-integration-analysis.md`
- `docs/database/` altındaki bütün dokümanlar
- PDD-001, PDD-002, PDD-003 ve PDD-004 prompt arşivleri
- Mevcut Maven bağımlılıkları ve Spring Boot yapılandırmaları
- `V1__initial_mobile_schema.sql`

Mevcut veri sözlüğüne ve fiziksel veritabanına uygun geliştirme yap. Sütun ve tablo isimlerini tahmin etme.

## 4. Kullanıcı rolleri

Mobil uygulamada yalnızca iki temel kullanıcı rolü bulunacaktır.

### 4.1. COMPANY_ADMIN – Şirket Admini

Şirket admini kendi şirketinin yönetim ve saha operasyonlarından sorumludur.

İlerleyen modüllerde aşağıdaki işlemleri gerçekleştirebilecektir:

- Mobil uygulamaya giriş ve çıkış.
- Kendi şirketinin görevlerini görüntüleme.
- Görev oluşturma ve personele atama.
- Kendisine görev atama.
- Kendisine atanan bakım ve arıza görevlerini gerçekleştirme.
- Kontrol listesi doldurma.
- Fotoğraf, saha notu ve müşteri imzası ekleme.
- Diğer personellerin tamamladığı görevleri inceleme.
- Görev onaylama veya düzeltmeye gönderme.
- Kendi şirketinin personel bilgilerini yönetme.
- Şirket raporlarını görüntüleme.
- Bildirim ve profil işlemleri.

Şirket admininin kendi gerçekleştirdiği görevi onaylama kuralı henüz kesinleşmemiştir. Bu aşamada kendiliğinden bir onay politikası oluşturma.

### 4.2. FIELD_PERSONNEL – Saha Personeli

Saha personeli kendisine atanan teknik servis, bakım ve arıza görevlerini gerçekleştiren kullanıcıdır.

İlerleyen modüllerde aşağıdaki işlemleri gerçekleştirebilecektir:

- Mobil uygulamaya giriş ve çıkış.
- Kendisine atanan görevleri görüntüleme.
- Bakım ve arıza işlemlerini gerçekleştirme.
- Kontrol listesi doldurma.
- Kullanılan malzemeleri kaydetme.
- Fotoğraf, saha notu ve müşteri imzası ekleme.
- Görevi yönetici onayına gönderme.
- Düzeltme istenen görevleri yeniden düzenleme.
- Bildirim ve profil işlemleri.

Saha personeli başka personellerin görevlerini yönetemez, görev onaylayamaz ve şirket yönetim işlemlerini gerçekleştiremez.

### 4.3. Super Admin

Super Admin yalnızca CRM Web uygulamasında bulunacaktır.

Mobil uygulamada Super Admin rolü, oturumu veya şirketler üstü veri erişimi oluşturulmayacaktır.

### 4.4. Rol yönetimi

- Mevcut `COMPANY_ADMIN` ve `FIELD_PERSONNEL` rol kodlarını koru.
- Her kullanıcı başlangıçta tek mobil role sahip olacaktır.
- Kullanıcının rolü backend tarafından belirlenecektir.
- Kullanıcı giriş isteğinde rol seçemeyecektir.
- İstemciden gönderilen rol bilgisine güvenilmeyecektir.
- Şirket admini için saha işlemleri yapabilme yetkisini merkezi yetki modelinde destekle.
- Gelecekteki modüllerin yetki politikalarını dokümante et; bu aşamada ilgili iş modüllerini geliştirme.

## 5. CRM ve Mobile kimlik doğrulama ilişkisi

CRM sistemi ortak kullanıcı kimliğinin, hesap durumunun, şirket ilişkisinin ve yetkilerin ana kaynağıdır.

Mobile Backend ise mobil oturumların ve mobil kullanıcı izdüşümlerinin sahibidir.

Temel kurallar:

- Şirket admini CRM hesabıyla mobil uygulamaya giriş yapabilmelidir.
- Saha personeli CRM üzerinden oluşturulan ve mobil erişim izni verilen hesabıyla giriş yapabilmelidir.
- CRM kullanıcılarının parolaları veya parola hash değerleri mobil veritabanına kopyalanmayacaktır.
- Mobile Backend, CRM veritabanına doğrudan bağlanmayacaktır.
- Kimlik doğrulama iletişimi REST API üzerinden gerçekleştirilecektir.
- CRM tarafından doğrulanmayan kullanıcı için mobil oturum oluşturulmayacaktır.
- Pasif kullanıcılar, askıya alınmış şirketler ve mobil erişim yetkisi olmayan hesaplar giriş yapamayacaktır.

Mevcut CRM analiz dokümanlarında WEB/MOBILE/NONE erişim değerleri ve mobil giriş kısıtlamaları bulunmaktadır.

Mevcut CRM giriş endpoint'inin mobil kullanıcıları desteklediğini varsayma.

CRM tarafında gerekli mobil kimlik doğrulama sözleşmesi henüz uygulanmamışsa:

1. Mobile Backend içerisinde CRM kimlik doğrulama istemcisinin arayüzünü ve REST adaptörünü hazırla.
2. CRM tarafından sağlanması gereken istek ve cevap sözleşmesini dokümante et.
3. CRM servis adresini ortam değişkeni üzerinden yapılandır.
4. CRM erişilemediğinde güvenli biçimde giriş işlemini reddet.
5. Testlerde kontrollü mock CRM cevapları kullanılabilir.
6. Gerçek çalışma ortamında mock kimlik doğrulama veya sabit kullanıcı kabulü kullanma.
7. CRM kaynak kodunu ve veritabanını değiştirme.
8. Gerçek CRM entegrasyonunu tamamlanmış olarak raporlama.

## 6. Kullanılacak veritabanı tabloları

Kimlik doğrulama kapsamında mevcut veri modelindeki aşağıdaki tablolar kullanılacaktır:

- `organizasyonlar`
- `kullanicilar`
- `roller`
- `kullanici_rolleri`
- `mobil_cihazlar`
- `mobil_oturumlar`

Bu tablolar için mevcut veri sözlüğüne uygun JPA Entity ve Repository sınıflarını oluştur.

Diğer 16 uygulama tablosuna ait iş modüllerini bu aşamada geliştirme.

CRM tarafından doğrulanan kullanıcı ve organizasyon bilgilerini mevcut dış kimlik alanları üzerinden mobil veritabanıyla eşleştir.

Kullanıcı ve organizasyon eşleştirmelerini transaction içerisinde gerçekleştir.

V1 migration dosyasını değiştirme. Şema değişikliği gerekirse nedenini raporla ve proje sahibinin onayını bekle.

İki sabit rolün veritabanında bulunması için gerekiyorsa yalnızca bu rol kayıtlarını içeren yeni bir Flyway migration hazırla. Örnek şirket, admin veya saha personeli oluşturma.

## 7. Backend katmanları

PDD-001 kapsamında oluşturulan katmanlı mimariye uygun çalış.

Aşağıdaki paketleri sorumluluklarına uygun kullan:

- `controller`
- `service`
- `service.impl`
- `repository`
- `entity`
- `dto.request`
- `dto.response`
- `mapper`
- `security`
- `config`
- `exception`
- `enums`
- `validation`

Controller içerisinde doğrudan veritabanı işlemi veya iş mantığı yazma.

Entity nesnelerini doğrudan API cevabı olarak döndürme. Request ve Response DTO sınıfları kullan.

Bağımlılık enjeksiyonunda constructor injection tercih et.

Java sınıf, metot ve değişken isimlerini İngilizce yaz. Dokümantasyonu Türkçe hazırla.

## 8. Authentication API endpoint'leri

### 8.1. POST /api/auth/login

Kullanıcının e-posta, parola ve gerekli cihaz bilgileriyle giriş yapmasını sağlar.

İstek alanları:

- `email`
- `password`
- `deviceId`
- `deviceName` (isteğe bağlı)
- `platform`

İşlem sırası:

1. İstek alanlarını doğrula.
2. CRM kimlik doğrulama servisine güvenli istek gönder.
3. Kullanıcı, organizasyon, hesap durumu ve mobil erişim yetkisini doğrula.
4. Kullanıcının mobil rolünü belirle.
5. Yerel organizasyon ve kullanıcı kayıtlarını güvenli biçimde eşleştir.
6. Cihaz ve mobil oturum kaydını oluştur.
7. Access token ve refresh token üret.
8. Kullanıcı bilgilerini ve token bilgilerini döndür.

Başarılı cevapta aşağıdaki bilgiler bulunmalıdır:

- Access token
- Refresh token
- Token tipi
- Token geçerlilik süresi
- Kullanıcı kimliği
- CRM kullanıcı kimliği
- Ad ve soyad
- E-posta
- Organizasyon kimliği
- Organizasyon adı
- Kullanıcı rolü

Parola veya parola hash değeri API cevabında bulunmamalıdır.

### 8.2. POST /api/auth/refresh

- Refresh token doğrulanmalıdır.
- Oturumun aktifliği ve geçerlilik süresi kontrol edilmelidir.
- Kullanıcının güncel erişim durumu CRM sözleşmesine uygun olarak doğrulanmalıdır.
- Yeni access token ve yeni refresh token oluşturulmalıdır.
- Eski refresh token geçersiz hale getirilmelidir.
- Refresh token tekrar kullanımına karşı koruma sağlanmalıdır.
- Eşzamanlı yenileme isteklerinde güvenli transaction yönetimi uygulanmalıdır.

### 8.3. POST /api/auth/logout

- Mevcut mobil oturum sonlandırılmalıdır.
- Refresh token geçersiz hale getirilmelidir.
- Sonlandırılmış oturuma ait access token ile korumalı endpoint'lere erişim engellenmelidir.
- Diğer cihazlardaki oturumlar kendiliğinden sonlandırılmamalıdır.

### 8.4. GET /api/auth/me

Giriş yapan kullanıcının güncel profil, organizasyon ve rol bilgilerini döndürmelidir.

Kullanıcı kimliği JWT ve doğrulanmış güvenlik bağlamından alınmalıdır.

İstemciden farklı bir kullanıcı kimliği kabul edilmemelidir.

## 9. JWT ve oturum güvenliği

Spring Security ile JWT tabanlı stateless HTTP güvenlik yapılandırması oluştur.

- Access token geçerlilik süresi varsayılan 15 dakika.
- Refresh token geçerlilik süresi varsayılan 7 gün.
- Süreler yapılandırılabilir olmalıdır.
- JWT imzalama anahtarı ortam değişkeninden alınmalıdır.
- Güvensiz varsayılan JWT anahtarı kullanılmamalıdır.
- JWT imzası, issuer, audience ve expiration alanları doğrulanmalıdır.
- Token içerisinde kullanıcı, organizasyon, rol ve oturum kimliği bulunmalıdır.
- JWT içerisinde parola veya hassas profil bilgileri bulunmamalıdır.
- Refresh token güvenli rastgele değer olarak üretilmeli ve veritabanında yalnızca hash değeri saklanmalıdır.
- İptal edilmiş veya süresi dolmuş oturumlar kontrol edilmelidir.
- Rol değişiklikleri ve hesap iptallerinin mevcut oturumlara yansıması için gerekli mekanizmayı tanımla.
- CRM erişim durumu doğrulanamadığında güvenlik kontrollerini atlama.

JWT kütüphanesi seçiminde mevcut Spring Boot ve Spring Security sürümleriyle uyumluluğu kontrol et. Gereksiz bağımlılık ekleme.

## 10. Multi-tenant güvenliği

ELEVORA Mobile birden fazla şirket tarafından kullanılabilecek bir uygulamadır.

Her kullanıcı yalnızca kendi şirketinin verilerine erişebilmelidir.

- Organizasyon kimliğini doğrulanmış kullanıcı bağlamından al.
- İstemciden gelen organizasyon kimliğine doğrudan güvenme.
- Merkezi tenant context mekanizması oluştur.
- Repository sorgularında organizasyon kapsamını koru.
- Şirket adminine şirketler üstü erişim verme.
- Saha personelinin erişimini kendi şirketi ve ilerleyen modüllerde kendisine atanan görevlerle sınırla.
- Mevcut bileşik tenant foreign key yapılarını koru.
- Yetkisiz erişimi yalnızca frontend üzerinde engellemekle yetinme.

## 11. Spring Security yapılandırması

- Login ve refresh endpoint'leri gerekli kendi doğrulama mekanizmalarıyla erişilebilir olmalıdır.
- Logout ve kullanıcı bilgileri endpoint'leri kimlik doğrulaması gerektirmelidir.
- Diğer endpoint'ler varsayılan olarak korunmalıdır.
- Rol bazlı method security altyapısını etkinleştir.
- Merkezi rol ve yetki kontrol mekanizması oluştur.
- Kimliği doğrulanmamış isteklerde HTTP 401 döndür.
- Yetkisi bulunmayan doğrulanmış kullanıcılarda HTTP 403 döndür.
- CORS politikasını gereksiz şekilde bütün origin'lere açma.
- Cookie tabanlı oturum kullanılmıyorsa CSRF kararını gerekçesiyle dokümante et.
- Brute-force giriş denemelerine karşı hız sınırlama altyapısını değerlendir ve uygulanabilir korumayı test et.
- Canlı ortamda HTTPS kullanımını zorunlu güvenlik gereksinimi olarak dokümante et.

## 12. Hata yönetimi

Merkezi exception handling mekanizması oluştur.

Aşağıdaki durumları ele al:

- Geçersiz istek alanları: 400
- Geçersiz giriş bilgileri: 401
- Geçersiz veya süresi dolmuş token: 401
- Yetkisiz rol veya işlem: 403
- Mobil erişim izni bulunmayan doğrulanmış hesap: 403
- Pasif hesap veya askıya alınmış şirket: güvenli erişim reddi
- Çok fazla giriş denemesi: 429
- CRM servisine erişilememesi: 503
- Beklenmeyen sistem hatası: 500

Hata cevapları tutarlı bir JSON formatına sahip olmalıdır.

Kullanıcı hesabının varlığını gereksiz şekilde açığa çıkarma. Stack trace, parola, token ve dahili servis bilgilerini API cevaplarına veya loglara yazma.

## 13. Kullanıcı kayıt işlemi

Proje gereksinimlerinde kullanıcı kayıt mekanizması bulunmaktadır.

Ancak ELEVORA kurumsal ve çok kiracılı bir sistem olduğu için herkese açık, kontrolsüz kayıt mekanizması oluşturulmayacaktır.

Kullanıcı kayıt ve davet mekanizması CRM hesap yönetimiyle uyumlu olacak şekilde ayrı bir PDD aşamasında kesinleştirilecektir.

Bu aşamada:

- Herkese açık register endpoint'i oluşturma.
- Sahte kullanıcı kayıt mekanizması oluşturma.
- Kullanıcı kayıt gereksinimini tamamlanmış olarak işaretleme.

## 14. Test senaryoları

JUnit ve mevcut Spring Boot test altyapısını kullan.

Aşağıdaki senaryoları kapsayan unit ve integration testleri geliştir:

1. Şirket admininin başarılı giriş işlemi.
2. Saha personelinin başarılı giriş işlemi.
3. Yanlış parola ile girişin reddedilmesi.
4. Pasif kullanıcının girişinin reddedilmesi.
5. Askıya alınmış şirket kullanıcısının girişinin reddedilmesi.
6. Mobil erişim yetkisi bulunmayan kullanıcının reddedilmesi.
7. Super Admin rolünün mobil girişinin reddedilmesi.
8. Geçerli JWT ile korumalı endpoint erişimi.
9. Token olmadan korumalı endpoint erişiminin reddedilmesi.
10. Geçersiz imzalı veya süresi dolmuş JWT'nin reddedilmesi.
11. Geçerli refresh token ile token yenileme.
12. Eski refresh token'ın tekrar kullanımının reddedilmesi.
13. Logout sonrasında oturumun geçersiz hale gelmesi.
14. Saha personelinin admin yetkisi gerektiren işlemlere erişememesi.
15. Şirket admininin saha işlem yetkisine sahip olması.
16. Farklı organizasyon verilerine erişimin engellenmesi.
17. İstemci tarafından gönderilen sahte rol ve tenant bilgilerinin yetki sağlamaması.
18. CRM erişim hatasında giriş işleminin güvenli biçimde reddedilmesi.
19. Eşzamanlı refresh isteklerinin güvenli yönetilmesi.
20. Parola ve refresh token'ın açık metin olarak saklanmaması.

Henüz geliştirilmeyen iş modüllerinin yetki testlerini merkezi güvenlik politikası veya test kapsamındaki kontrollü endpoint'ler üzerinden gerçekleştir. Üretim ortamına sahte iş endpoint'leri ekleme.

CRM mock testleri ile gerçek CRM entegrasyon testlerini ayrı raporla.

Veri yazan testleri ayrı test veritabanında veya geri alınabilir transaction içerisinde gerçekleştir.

Mevcut CRM veritabanında hiçbir değişiklik yapma.

PostgreSQL parola zorunlu bağlantı senaryosunun önceki aşamada doğrulanamadığını dikkate al. Sunucu genelindeki kimlik doğrulama ayarlarını izinsiz değiştirme.

## 15. Dokümantasyon ve PDD arşivi

Aşağıdaki dosyaları oluştur:

- `docs/modules/authentication/01-authentication-requirements.md`
- `docs/modules/authentication/02-authentication-architecture.md`
- `docs/modules/authentication/03-api-contract.md`
- `docs/modules/authentication/04-role-permission-matrix.md`
- `docs/modules/authentication/05-crm-authentication-contract.md`
- `docs/modules/authentication/06-security-and-session-management.md`
- `docs/modules/authentication/07-test-scenarios-and-results.md`
- `prompts/Security/005-authentication-authorization-backend.md`

Şirket admininin saha işlemlerini gerçekleştirebilmesine ilişkin yeni tasarım kararını gereksinim ve yetki dokümanlarına izlenebilir şekilde işle.

Önceki PDD promptlarının orijinal metinlerini değiştirme.

Mevcut gereksinim kimliklerini koru. Değişiklikleri ve gerekçelerini dokümante et.

Ana README ve prompt indeksini güncelle.

PDD-005 promptunun tamamını değiştirmeden arşivle.

## 16. Kapsam dışı işlemler

Bu aşamada:

- Flutter frontend geliştirmesi yapma.
- Login ekranı tasarlama.
- UI/UX veya tema oluşturma.
- Super Admin mobil rolü oluşturma.
- Görev, bakım ve arıza iş modüllerini geliştirme.
- CRM kaynak kodunu değiştirme.
- CRM veritabanını değiştirme.
- Mevcut V1 migration dosyasını değiştirme.
- Onaysız tablo veya sütun değişikliği yapma.
- Sabit parola veya test kullanıcısı ekleme.
- Gizli bilgileri Git takibindeki dosyalara yazma.
- Git commit veya push işlemi gerçekleştirme.

## 17. Kabul kriterleri

- Mevcut katmanlı mimari korunmalıdır.
- İki mobil rol desteklenmelidir.
- Spring Security ve JWT altyapısı çalışmalıdır.
- Login, refresh, logout ve me endpoint'leri geliştirilmelidir.
- Mobil oturum yönetimi güvenli biçimde çalışmalıdır.
- Merkezi rol ve tenant kontrolü uygulanmalıdır.
- Mevcut PostgreSQL ve Flyway yapısı korunmalıdır.
- Gerçekleştirilen testler başarılı olmalıdır.
- CRM kimlik doğrulama sözleşmesi açıkça belgelenmelidir.
- Flutter kaynak kodları değiştirilmemelidir.
- PDD dokümantasyonu ve prompt arşivi hazırlanmalıdır.

CRM tarafında gerekli gerçek kimlik doğrulama endpoint'i mevcut değilse Mobile Backend geliştirmesi ve mock testleri tamamlanabilir. Ancak uçtan uca gerçek kullanıcı girişi tamamlanmış kabul edilmemelidir.

## 18. Sonuç raporu

Geliştirme sonunda Türkçe bir rapor hazırla.

Raporda aşağıdaki bilgiler bulunmalıdır:

- Oluşturulan ve güncellenen dosyalar.
- Geliştirilen Entity ve Repository sınıfları.
- Authentication endpoint'leri.
- JWT ve Spring Security yapılandırması.
- Rol ve yetki mekanizması.
- Tenant izolasyonu.
- Mobil oturum yönetimi.
- CRM kimlik doğrulama sözleşmesi.
- Gerçekleştirilen testler ve sonuçları.
- Maven build sonucu.
- Veritabanı değişiklikleri.
- CRM tarafında yapılması gereken işlemler.
- Açık kalan gereksinimler.
- PDD-005 tamamlanma durumu.

Başarıyla doğrulanmamış hiçbir işlemi tamamlanmış olarak gösterme.