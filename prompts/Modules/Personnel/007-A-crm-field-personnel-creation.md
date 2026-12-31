# PDD-007-A – ELEVORA CRM Saha Personeli Test Hesabının Oluşturulması

## 1. Proje bağlamı

ELEVORA Mobile, mevcut ELEVORA CRM web uygulamasıyla entegre çalışacak Flutter tabanlı bir mobil uygulamadır.

Mobil uygulamada iki kullanıcı rolü bulunmaktadır:

- COMPANY_ADMIN: Şirket yöneticisi.
- FIELD_PERSONNEL: Saha personeli.

PDD-001 ile PDD-006 arasındaki geliştirme aşamaları tamamlanmıştır. Mobil kimlik doğrulama altyapısı ve Flutter giriş ekranı hazırlanmıştır.

Bu aşamada mevcut CRM organizasyonuna bağlı bir saha personeli test hesabı oluşturulacaktır.

## 2. Proje konumları

CRM projesi:

`C:\crm Bitirme\CRM`

Mobil proje:

`C:\Mobil\ELEVORA Mobile`

CRM veritabanı: `crm_system_db`

Mobil veritabanı: `elevora_mobile_db`

CRM backend portu: 8081

Mobil backend portu: 8082

## 3. Mevcut şirket yöneticisi

Aşağıdaki mevcut CRM hesabının bağlı olduğu organizasyon kullanılacaktır:

- E-posta: jwt-test@crm.example.invalid
- Organizasyon: CRM JWT Test Organization
- CRM rolü: yonetici

Önceki incelemede kullanıcı ID ve organizasyon ID değerlerinin 1 olduğu belirlenmiştir. Ancak işlem öncesinde bu değerleri güncel veritabanından yeniden doğrula.

Yeni bir organizasyon veya şirket yöneticisi oluşturma.

Mevcut şirket yöneticisinin parolasını, rolünü, web erişimini ve diğer bilgilerini değiştirme.

## 4. Oluşturulacak saha personeli

Aşağıdaki bilgilerle bir test personeli oluştur:

| Alan | Değer |
|---|---|
| Ad | Ahmet |
| Soyad | Yılmaz |
| E-posta | aycrmjwttestorganization@gmail.com |
| Organizasyon | CRM JWT Test Organization |
| Unvan | Saha Teknisyeni |
| Uzmanlık | Asansör Bakım ve Teknik Servis |
| Hesap durumu | Aktif |
| Mobil erişim | Açık |
| Web erişim | Kapalı |
| Saha teknisyeni | Evet |
| Hedef mobil rol | FIELD_PERSONNEL |

E-posta oluşturma kuralı:

Adın ilk harfi + soyadın ilk harfi + boşluklardan ve özel karakterlerden arındırılmış küçük harfli şirket adı + @gmail.com.

Bu e-posta yalnızca yerel geliştirme ve test amacıyla kullanılacaktır. Gerçek bir Gmail hesabı oluşturma, e-posta gönderme veya harici doğrulama işlemi gerçekleştirme.

Telefon, adres, kimlik numarası gibi gereksiz kişisel bilgileri uydurma. Zorunlu alanlar varsa mevcut doğrulama kurallarını incele ve geliştiriciye bildir.

## 5. Parola yönetimi

Test hesabının başlangıç parolası geliştirici tarafından çalışma sırasında sağlanacaktır.

Gerekli parolayı güvenli bir çalışma zamanı girdisi üzerinden al.

- Parolayı düz metin olarak veritabanına kaydetme.
- CRM'nin mevcut PasswordEncoder ve parola oluşturma mekanizmasını kullan.
- Mevcut BCrypt parola güvenliği kurallarını koru.
- Parolayı kaynak koda, migration dosyasına, Markdown dosyasına, loglara veya Git geçmişine yazma.
- Parola hash değerini raporda gösterme.
- Zorunlu parola değiştirme politikasını atlatma. Mevcut politika ilk mobil girişe engel oluşturuyorsa bunu raporla.

## 6. Mevcut CRM altyapısının incelenmesi

Personel oluşturulmadan önce aşağıdaki bileşenleri incele:

- Kullanıcı entity sınıfı.
- Kullanıcı repository sınıfı.
- Personel oluşturma servisleri.
- Organizasyon yönetimi.
- Rol ve yetki yönetimi.
- Kullanıcı erişim türleri.
- PasswordEncoder yapılandırması.
- Kullanıcı oluşturma doğrulamaları.
- PostgreSQL tablo kısıtları.
- Tenant izolasyonu.

Özellikle aşağıdaki tabloları ve alanları kontrol et:

- organizasyonlar
- kullanicilar
- roller
- kullanici_rolleri
- access_type
- mobile_enabled
- saha_teknisyeni
- personel_eposta
- unvan
- uzmanlik
- aktiflik durumu

Gerçek alan isimlerini ve kabul edilen değerleri kaynak kod ve veritabanından doğrula.

## 7. Kullanıcı oluşturma kuralları

Personel hesabını mümkünse CRM'nin mevcut personel oluşturma servisi veya yetkilendirilmiş API üzerinden oluştur.

Mevcut iş kurallarını atlayarak doğrudan SQL INSERT işlemi yapma.

Mevcut personel oluşturma altyapısı işlemi desteklemiyorsa geliştirmeye başlamadan önce eksikliği raporla ve onay iste.

Aşağıdaki koşulları sağla:

1. Personel mevcut şirket yöneticisiyle aynı organizasyona bağlı olmalıdır.
2. Personel yalnızca kendi organizasyonu kapsamında yetkilendirilmelidir.
3. CRM'nin mevcut mobil personel erişim türü kullanılmalıdır.
4. Mobil erişim aktif olmalıdır.
5. Saha teknisyeni özelliği aktif olmalıdır.
6. Şirket yöneticisi veya Super Admin yetkileri verilmemelidir.
7. Mevcut CRM teknisyen rolü ve FIELD_PERSONNEL eşlemesi incelenmelidir.
8. Aynı e-posta adresiyle ikinci bir kullanıcı oluşturulmamalıdır.
9. İşlem yeniden çalıştırıldığında mükerrer kayıt oluşmamalıdır.
10. Mevcut hesap farklı bir organizasyona aitse işlem durdurulmalıdır.

CRM'de yeni rol veya erişim türü oluşturmak gerekiyorsa kendiliğinden oluşturma. Önce geliştirici onayı iste.

## 8. Mobil veritabanı kuralları

Bu aşamada mobil veritabanına manuel olarak kullanıcı ekleme.

Aşağıdaki tablolara doğrudan test verisi ekleme:

- organizasyonlar
- kullanicilar
- kullanici_rolleri
- mobil_oturumlar
- mobil_cihazlar

Mobil veritabanındaki organizasyon ve kullanıcı kayıtları, ilerleyen aşamada CRM üzerinden gerçekleştirilecek başarılı kimlik doğrulaması sonucunda otomatik olarak oluşturulacaktır.

CRM parola hashlerini mobil veritabanına kopyalama.

İki sistemin backend ve veritabanı bağımsızlığını koru.

## 9. Test ve doğrulama

Personel oluşturulduktan sonra aşağıdaki kontrolleri gerçekleştir:

| Test ID | Test senaryosu | Beklenen sonuç |
|---|---|---|
| TC-007A-01 | Personel kaydının oluşturulması | Başarılı |
| TC-007A-02 | Organizasyon eşleşmesi | Mevcut test organizasyonuyla aynı |
| TC-007A-03 | E-posta benzersizliği | Tek kullanıcı kaydı |
| TC-007A-04 | Mobil erişim kontrolü | Aktif |
| TC-007A-05 | Saha teknisyeni kontrolü | Aktif |
| TC-007A-06 | Yönetici yetkisi kontrolü | Yönetici yetkisi bulunmamalı |
| TC-007A-07 | Parola güvenliği | CRM PasswordEncoder ile doğrulanmalı |
| TC-007A-08 | Mevcut şirket admini | Bilgileri ve yetkileri değişmemeli |
| TC-007A-09 | Tenant izolasyonu | Personel doğru organizasyona bağlı olmalı |
| TC-007A-10 | Mobil veritabanı | Manuel kullanıcı kaydı oluşturulmamalı |
| TC-007A-11 | CRM web erişimi | Mobil personelin web erişimi reddedilmeli |
| TC-007A-12 | Tekrarlanan oluşturma işlemi | Mükerrer kayıt oluşmamalı |

Gerçekleştirilen testleri ve yalnızca kaynak kod üzerinden incelenen kontrolleri birbirinden ayır.

CRM mobil kimlik doğrulama uçları henüz tamamlanmadığından gerçek mobil giriş testi gerçekleştirilemiyorsa bunu açıkça belirt. Başarılı olmayan bir giriş testini başarılı olarak raporlama.

## 10. PDD dokümantasyonu

Mobil proje içerisindeki mevcut PDD dokümantasyon yapısını koru.

Bu promptun tamamını, herhangi bir özetleme veya yeniden yazma yapmadan aşağıdaki dosyaya kaydet:

`prompts/Modules/Personnel/007-A-crm-field-personnel-creation.md`

Aşağıdaki dokümantasyon dosyalarını oluştur:

`docs/modules/authentication/11-crm-test-accounts.md`

`docs/modules/authentication/12-field-personnel-creation-test-results.md`

Dokümanlarda aşağıdaki bilgileri belirt:

- Test hesabının oluşturulma amacı.
- Organizasyon bağlantısı.
- Şirket yöneticisi ve saha personeli arasındaki rol farkları.
- E-posta oluşturma kuralı.
- Kullanıcı oluşturma yöntemi.
- CRM erişim türü.
- Mobil erişim politikası.
- Test senaryoları ve gerçek sonuçları.
- Değiştirilen dosyalar.
- Gerçek mobil giriş için kalan eksiklikler.

Ana README, prompt indeksi ve ilgili gereksinim izlenebilirliği kayıtlarını güncelle.

Önceki PDD promptlarını değiştirme.

Parolaları ve diğer gizli bilgileri dokümantasyona ekleme.

## 11. Bu aşamada yapılmayacak işlemler

- Yeni şirket oluşturma.
- Mevcut şirket adminini değiştirme.
- Mobil veritabanına manuel kullanıcı ekleme.
- Sahte kimlik doğrulama mekanizması oluşturma.
- Mobil giriş ekranını değiştirme.
- Dashboard geliştirme.
- CRM mobil kimlik doğrulama uçlarını geliştirme.
- Gereksiz migration oluşturma.
- Git commit veya push işlemi yapma.

## 12. Sonuç raporu

İşlem tamamlandığında aşağıdaki bilgileri raporla:

- Personel oluşturuldu mu?
- Kullanıcı ID değeri nedir?
- Hangi organizasyona bağlıdır?
- CRM rolü nedir?
- Mobil erişim türü nedir?
- Saha teknisyeni özelliği aktif mi?
- Mevcut şirket yöneticisi korundu mu?
- Hangi testler gerçekleştirildi?
- Hangi testler başarılı oldu?
- Hangi testler gerçekleştirilemedi?
- Hangi dosyalar oluşturuldu veya güncellendi?
- Gerçek mobil giriş için hangi geliştirmeler kaldı?

Bu aşamanın kapsamı yalnızca mevcut CRM organizasyonuna bağlı saha personeli test hesabının güvenli şekilde oluşturulması ve PDD yaklaşımına uygun olarak belgelenmesidir.