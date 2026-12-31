# PDD-007-B – ELEVORA Mobile Bağımsız Kimlik Doğrulama Altyapısının Geliştirilmesi

## 1. Mimari karar değişikliği

ELEVORA Mobile projesinin geliştirme sürecinde yeni bir mimari karar alınmıştır.

Mevcut ELEVORA CRM web uygulaması çalışır durumdadır. CRM uygulamasının mevcut işleyişini riske atmamak amacıyla mobil uygulamanın tüm modülleri tamamlanana kadar iki sistem arasında entegrasyon gerçekleştirilmeyecektir.

ELEVORA Mobile, geliştirme sürecinde kendi Spring Boot backend'i ve PostgreSQL veritabanıyla tamamen bağımsız çalışacaktır.

CRM entegrasyonu projenin son aşamasına ertelenmiştir.

Bu karar önceki PDD çalışmalarının tarihsel kayıtlarını geçersiz kılmaz. Önceki promptlar değiştirilmeden yeni mimari karar ayrıca belgelenmelidir.

## 2. Proje bilgileri

- Proje: ELEVORA Mobile
- Proje dizini: C:\Mobil\ELEVORA Mobile
- Backend: Java 17 ve Spring Boot
- Frontend: Flutter
- Veritabanı: PostgreSQL 17
- Veritabanı adı: elevora_mobile_db
- Backend portu: 8082

Mevcut katmanlı mimari korunmalıdır.

## 3. Bu aşamanın amacı

Mobil uygulamanın CRM bağlantısı gerektirmeden kendi veritabanındaki kullanıcılar üzerinden kimlik doğrulaması yapabilmesini sağla.

Aşağıdaki işlemler bağımsız olarak çalışmalıdır:

- E-posta ve parola ile giriş.
- Kullanıcı ve organizasyon aktiflik kontrolü.
- Rol bazlı yetkilendirme.
- JWT access token oluşturma.
- Refresh token oluşturma ve yenileme.
- Oturum doğrulama.
- Oturum kapatma.
- Kullanıcının güncel profil bilgilerinin alınması.

CRM bağlantı ayarlarının boş olması yerel kimlik doğrulamasını engellememelidir.

## 4. Mevcut altyapının incelenmesi

Geliştirmeye başlamadan önce aşağıdaki PDD aşamalarını ve kaynak kodlarını incele:

- PDD-002 gereksinim analizi.
- PDD-003 veritabanı tasarımı.
- PDD-004 veritabanı kurulumu.
- PDD-005 kimlik doğrulama backend.
- PDD-005-R01 yapılandırma düzeltmesi.
- PDD-005-R02 yerel geliştirme yapılandırması.
- PDD-006 Flutter giriş ekranı.
- PDD-007-A ve ilgili doğrulama ve revizyon çalışmaları.

Mevcut CRM REST adaptörünü, AuthServiceImpl sınıfını, JWT altyapısını, kullanıcı entity sınıflarını, repository sınıflarını ve Flutter API sözleşmesini incele.

Çalışan altyapıyı gereksiz yere yeniden yazma.

## 5. Kimlik doğrulama mimarisi

Kimlik doğrulama sağlayıcısını mevcut katmanlı mimariye uygun şekilde soyutla.

Yerel kimlik doğrulama sağlayıcısı mobil veritabanını kullanmalıdır.

Mevcut CRM kimlik doğrulama adaptörünü ileride kullanılmak üzere koru ancak şu anda çalıştırma.

Varsayılan çalışma modu bağımsız yerel kimlik doğrulama olmalıdır.

Yerel kimlik doğrulama başarısız olduğunda CRM üzerinden otomatik giriş denemesi yapılmamalıdır.

İleride CRM entegrasyonuna geçildiğinde kimlik doğrulama sağlayıcısının değiştirilebilmesini sağlayacak genişletilebilir bir yapı oluştur.

## 6. Veritabanı değişiklikleri

Mevcut 22 uygulama tablosunu ve ilişkilerini incele.

Bağımsız kullanıcı kimlik doğrulaması için gerekli alanları belirle.

Gerekli olması durumunda yeni Flyway migration dosyası oluştur:

`V3__local_authentication_support.sql`

Aşağıdaki kurallara uy:

- V1 ve V2 migration dosyalarını değiştirme.
- Mevcut tabloları silme.
- Mevcut tenant izolasyonunu koru.
- Parola hash alanını güvenli şekilde tanımla.
- Yerel kullanıcı ve organizasyonların CRM kimliklerine bağımlı olmadan oluşturulabilmesini sağla.
- Sahte CRM ID değerleri üretme.
- CRM ID alanlarının null olabilmesi gerekiyorsa mevcut benzersizlik ve foreign key kurallarını incele.
- İleride CRM eşlemesi yapılabilmesini mümkün kıl.
- Veritabanı değişikliklerini veri sözlüğüne, ERD'ye ve kısıt dokümantasyonuna yansıt.

Gereksiz yeni tablo oluşturma. Zorunlu şema değişikliklerini gerekçeleriyle raporla.

## 7. Parola güvenliği

Spring Security PasswordEncoder altyapısını kullan.

Parolaları BCrypt ile hashleyerek sakla.

- Düz metin parola saklama.
- CRM veritabanından parola hash değeri kopyalama.
- Sabit parola kontrolü yapma.
- Test hesaplarına özel kimlik doğrulama istisnası oluşturma.
- Parolaları loglama.
- Parolaları Git tarafından takip edilen dosyalara yazma.

Mevcut giriş denemesi sınırlamalarını ve güvenlik politikalarını koru.

## 8. Mobil kullanıcı rolleri

Mevcut iki rol korunacaktır:

### COMPANY_ADMIN

- Kendi organizasyonundaki yönetim işlemlerini gerçekleştirebilir.
- Personel ve görev yönetimi yapabilir.
- Kendisine atanmış saha görevlerini gerçekleştirebilir.
- Yetkili olduğu diğer personelin işlemlerini onaylayabilir.

### FIELD_PERSONNEL

- Kendisine atanmış görevleri görüntüleyebilir.
- Bakım ve arıza işlemlerini gerçekleştirebilir.
- Kontrol listesi doldurabilir.
- Fotoğraf, not ve müşteri imzası ekleyebilir.
- İşlemlerini onaya gönderebilir.
- Yönetici yetkilerine sahip olamaz.

Bu aşamada yalnızca kimlik doğrulama ve mevcut yetkilendirme altyapısını geliştir. Henüz tamamlanmamış iş modüllerini geliştirme.

## 9. Yerel test organizasyonu

Mobil veritabanında aşağıdaki bağımsız test organizasyonunu oluştur:

- Organizasyon adı: CRM JWT Test Organization
- Durum: Aktif

Bu organizasyon yalnızca mobil sistemin yerel test organizasyonudur.

CRM organizasyonuyla aynı adı taşıması, sistemlerin birbirine bağlandığı anlamına gelmez.

Gerçek CRM organizasyon ID değerini doğrulanmış bir entegrasyon ilişkisi olmadan kullanma.

## 10. Yerel şirket admini test hesabı

Aşağıdaki bilgilerle mobil veritabanında bağımsız bir şirket admini oluştur:

- E-posta: jwt-test@crm.example.invalid
- Organizasyon: CRM JWT Test Organization
- Rol: COMPANY_ADMIN
- Durum: Aktif

Başlangıç parolasını geliştiriciden güvenli ve maskeli çalışma zamanı girdisiyle al.

Bu hesap CRM hesabının kopyalanmış kimlik doğrulama kaydı değildir. Mobil sistemde bağımsız olarak oluşturulan yerel test hesabıdır.

## 11. Yerel saha personeli test hesabı

Aşağıdaki bilgilerle ikinci test hesabını oluştur:

- Adı: Ahmet
- Soyadı: Yılmaz
- E-posta: aycrmjwttestorganization@gmail.com
- Organizasyon: CRM JWT Test Organization
- Rol: FIELD_PERSONNEL
- Unvan: Saha Teknisyeni
- Durum: Aktif

Başlangıç parolasını geliştiriciden güvenli ve maskeli çalışma zamanı girdisiyle al.

Her iki test hesabı da aynı yerel organizasyona bağlı olmalıdır.

E-posta adreslerini yalnızca yerel test kimliği olarak kullan. Gerçek e-posta gönderme veya harici doğrulama yapma.

Test hesaplarını üretim ortamında otomatik oluşturma.

Test verisi oluşturma işlemini tekrar çalıştırılabilir ve mükerrer kayıt üretmeyecek bir geliştirme mekanizmasıyla gerçekleştir.

## 12. REST API sözleşmesi

Mevcut API uçlarını koru:

- POST /api/auth/login
- POST /api/auth/refresh
- POST /api/auth/logout
- GET /api/auth/me

Flutter uygulamasının kullandığı mevcut request ve response yapısını mümkün olduğunca değiştirme.

Yerel giriş işlemi aşağıdaki sırayla gerçekleştirilmelidir:

1. Kullanıcı e-posta adresiyle bulunur.
2. Parola BCrypt ile doğrulanır.
3. Kullanıcı aktifliği kontrol edilir.
4. Organizasyon aktifliği kontrol edilir.
5. Kullanıcının rolü belirlenir.
6. Cihaz ve oturum bilgileri kaydedilir.
7. Access token ve refresh token oluşturulur.
8. Kullanıcı bilgileri Flutter uygulamasına döndürülür.

Refresh ve korumalı isteklerde güncel kullanıcı, organizasyon, rol ve oturum durumunu yerel veritabanından kontrol et.

CRM servislerini çağırma.

## 13. Flutter giriş ekranı

Mevcut PDD-006 giriş ekranı tasarımını koru.

- ELEVORA logosunu değiştirme.
- Renkleri değiştirme.
- Form tasarımını değiştirme.
- Mevcut hata mesajlarını ve doğrulama mekanizmasını koru.
- Güvenli token saklama mekanizmasını koru.

Başarılı girişten sonra mevcut rol yönlendirme callback'inin çalıştığını doğrula.

Ana sayfa henüz geliştirilmediği için gerekli olması durumunda yalnızca oturumun başarılı olduğunu ve kullanıcının rolünü gösteren geçici bir doğrulama ekranı oluştur.

Bu ekran gerçek dashboard olarak değerlendirilmemelidir. PDD-008 aşamasında tasarlanacak ana sayfayla değiştirilecektir.

Geçici ekranda parola veya token gösterme. Çıkış yapma işlemini destekle.

## 14. Backend çalıştırma

PDD-005-R02 kapsamında oluşturulan yerel yapılandırmayı koru.

Backend aşağıdaki komutla çalışabilmelidir:

`mvn spring-boot:run`

Her başlangıçta veritabanı veya JWT ortam değişkenlerinin yeniden tanımlanması gerekmemelidir.

Yerel gizli yapılandırma dosyası Git tarafından takip edilmemelidir.

## 15. Test senaryoları

Aşağıdaki senaryoları gerçekleştir:

| Test ID | Senaryo | Beklenen sonuç |
|---|---|---|
| TC-007B-01 | Şirket admini doğru bilgilerle giriş | Başarılı |
| TC-007B-02 | Saha personeli doğru bilgilerle giriş | Başarılı |
| TC-007B-03 | Yanlış parola | 401 |
| TC-007B-04 | Kayıtlı olmayan e-posta | 401 |
| TC-007B-05 | Pasif kullanıcı | Giriş reddedilir |
| TC-007B-06 | Pasif organizasyon | Giriş reddedilir |
| TC-007B-07 | Şirket admini rol kontrolü | COMPANY_ADMIN |
| TC-007B-08 | Saha personeli rol kontrolü | FIELD_PERSONNEL |
| TC-007B-09 | Geçerli JWT ile profil sorgulama | Başarılı |
| TC-007B-10 | Geçersiz JWT | 401 |
| TC-007B-11 | Refresh token yenileme | Başarılı |
| TC-007B-12 | Eski refresh token tekrar kullanımı | Reddedilir |
| TC-007B-13 | Oturum kapatma | Başarılı |
| TC-007B-14 | Kapatılmış oturumla erişim | Reddedilir |
| TC-007B-15 | Yetkisiz yönetici işlemi | 403 |
| TC-007B-16 | Farklı organizasyon verisine erişim | Reddedilir |
| TC-007B-17 | CRM backend kapalıyken giriş | Başarılı |
| TC-007B-18 | CRM bağlantı ayarları boşken giriş | Başarılı |
| TC-007B-19 | Test verisi oluşturmanın tekrarlanması | Mükerrer kayıt oluşmaz |
| TC-007B-20 | Flutter şirket admini giriş akışı | Başarılı |
| TC-007B-21 | Flutter saha personeli giriş akışı | Başarılı |
| TC-007B-22 | Parola saklama güvenliği | Düz metin parola bulunmaz |
| TC-007B-23 | Uygulama yeniden açıldığında oturum kontrolü | Başarılı |
| TC-007B-24 | Yerel kullanıcı rolü veya aktifliği değiştiğinde mevcut oturum | Güncel yetkilere göre kontrol edilir |

Mevcut backend ve Flutter testlerini de yeniden çalıştır.

Yıkıcı ve negatif testleri yalıtılmış test veritabanında gerçekleştir.

Pixel 6a Android emülatöründe mümkünse iki test hesabıyla gerçek giriş işlemini doğrula.

Gerçekleştirilemeyen testleri başarılı olarak raporlama.

## 16. PDD dokümantasyonu

Bu promptun tamamını değiştirmeden aşağıdaki dosyaya kaydet:

`prompts/Security/007-B-independent-mobile-authentication.md`

Aşağıdaki dokümanları oluştur:

- `docs/architecture/02-independent-development-decision.md`
- `docs/modules/authentication/15-local-authentication-architecture.md`
- `docs/modules/authentication/16-local-test-accounts.md`
- `docs/modules/authentication/17-local-authentication-test-results.md`

Veritabanı tasarımında değişiklik yapılmışsa ilgili dokümanları güncelle.

Ana README, prompt indeksi ve gereksinim izlenebilirliği belgesini güncelle.

Önceki CRM entegrasyon kararlarının tarihsel kayıtlarını koru. Güncel geliştirme kararının bağımsız mobil sistem olduğunu açıkça belirt.

CRM entegrasyonunun ertelendiğini ve tamamlanmadığını belgele.

Parolaları, parola hashlerini, JWT anahtarlarını ve tokenları dokümantasyona ekleme.

## 17. Kapsam dışında kalan işlemler

- CRM kaynak kodunu değiştirme.
- CRM veritabanını değiştirme.
- CRM backend'e istek gönderme.
- CRM mobil kimlik doğrulama uçlarını geliştirme.
- CRM hesaplarını veya organizasyonlarını senkronize etme.
- Dashboard tasarlama.
- Yeni iş modülleri geliştirme.
- Mevcut güvenlik mekanizmalarını devre dışı bırakma.
- Sahte başarılı giriş üretme.
- Git commit veya push işlemi yapma.

## 18. Sonuç raporu

İşlem tamamlandığında aşağıdaki bilgileri ayrıntılı olarak raporla:

- Bağımsız kimlik doğrulama mimarisi.
- Değiştirilen kaynak kod dosyaları.
- Oluşturulan migration ve şema değişiklikleri.
- Yerel test organizasyonu.
- Oluşturulan iki test hesabı ve rolleri.
- Gerçekleştirilen backend ve frontend testleri.
- Başarılı ve başarısız testler.
- Emülatör doğrulaması.
- PDD dokümantasyonu.
- Backend ve frontend çalıştırma komutları.
- Kalan eksiklikler.

CRM kapalıyken iki yerel test hesabıyla gerçek kimlik doğrulaması sağlanmadan bu aşamayı tamamlanmış olarak işaretleme.