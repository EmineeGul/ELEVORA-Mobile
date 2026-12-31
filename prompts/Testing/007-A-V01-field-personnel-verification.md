# PDD-007-A-V01 – CRM Saha Personeli Hesabı ve Mobil Giriş Doğrulaması

## 1. Amaç

PDD-007-A kapsamında oluşturulan saha personeli test hesabının mevcut durumunu doğrula. Ayrıca mobil uygulamada gerçekleştirilen giriş denemesinde karşılaşılan hizmet hatasının nedenini belirle.

## 2. Kontrol edilecek test hesabı

CRM veritabanında aşağıdaki hesabı salt okunur sorgularla kontrol et:

- Adı: Ahmet
- Soyadı: Yılmaz
- E-posta: [aycrmjwttestorganization@gmail.com](mailto:aycrmjwttestorganization@gmail.com)
- Organizasyon: CRM JWT Test Organization

## 3. Kullanıcı doğrulama kontrolleri

1. Kullanıcı gerçekten oluşturuldu mu?
2. Kullanıcı ID ve organizasyon ID değerleri nedir?
3. Mevcut şirket adminiyle aynı organizasyona mı bağlı?
4. Kullanıcı aktif mi?
5. MOBILE_ONLY erişim politikası doğru uygulanmış mı?
6. mobile_enabled ve saha_teknisyeni değerleri doğru mu?
7. Kullanıcının parola hash kaydı mevcut mu?
8. Zorunlu parola değişikliği bekliyor mu?
9. Kullanıcıya yanlışlıkla şirket admini yetkisi verilmiş mi?
10. PDD-007-A dokümantasyonu ve test sonuçları tamamlandı mı?
11. Ayrı bir CRM teknisyen rolü oluşturmadan mevcut saha personeli temsilinin korunduğunu doğrula.
12. Mevcut şirket admininin bilgilerinin ve erişim yetkilerinin değiştirilmediğini kontrol et.

## 4. Mobil veritabanı doğrulaması

elevora_mobile_db veritabanında aşağıdaki tabloların kayıt sayılarını kontrol et:

- organizasyonlar
- kullanicilar
- roller
- kullanici_rolleri
- mobil_oturumlar
- mobil_cihazlar

CRM kimlik doğrulaması gerçekleşmeden mobil veritabanına manuel kullanıcı kaydı eklenmediğini doğrula.

## 5. Mobil giriş hatasının incelenmesi

Flutter uygulamasında saha personeli hesabıyla giriş yapılmaya çalışıldığında aşağıdaki hata mesajı alınmıştır:



"Giriş hizmeti şu anda kullanılamıyor. Lütfen daha sonra tekrar deneyiniz."



Aşağıdaki kontrolleri gerçekleştir:

- Mobile Backend çalışıyor mu?
- CRM Backend çalışıyor mu?
- İki backend arasındaki bağlantı yapılandırılmış mı?
- CRM mobil kimlik doğrulama uçları mevcut mu?
- Mevcut backend loglarında hangi HTTP durum kodu görülüyor?
- Hatanın kesin nedeni nedir?
- Hata, kimlik doğrulama entegrasyonundan mı yoksa Flutter yönlendirme mekanizmasından mı kaynaklanıyor?

Kesin olarak doğrulanamayan bulguları tahmin olarak belirt.

## 6. PDD dokümantasyonu

Bu doğrulama promptunun tamamını değiştirmeden aşağıdaki dosyaya kaydet:



`prompts/Testing/007-A-V01-field-personnel-verification.md`



Gerçekleştirilen kontrolleri, beklenen sonuçları, gerçek sonuçları ve tespit edilen eksiklikleri aşağıdaki dosyaya kaydet:



`docs/modules/authentication/13-field-personnel-verification-results.md`



Prompt indeksini ve ilgili gereksinim izlenebilirliği kayıtlarını güncelle.



PDD-007-A dahil olmak üzere önceki prompt dosyalarını değiştirme.

## 7. İşlem sınırları

- Kaynak kod değiştirme.
- Veritabanı kaydı ekleme, silme veya güncelleme.
- Yeni kullanıcı oluşturma.
- Migration oluşturma.
- CRM erişim politikalarını değiştirme.
- Flutter giriş ekranını değiştirme.
- Tespit edilen hataları kendiliğinden düzeltme.
- Parola, parola hashleri, JWT anahtarları ve tokenları rapora veya dokümantasyona yazma.
- Belirtilen PDD dokümantasyon dosyaları dışında değişiklik yapma.
- Git commit veya push işlemi yapma.

## 8. Sonuç raporu

Her kontrol için aşağıdaki durumlardan birini kullan:

- PASS: Başarıyla doğrulandı.
- FAIL: Beklenen koşul sağlanmadı.
- BLOCKED: Gerekli altyapı veya erişim bulunmadığından doğrulanamadı.
- NOT RUN: Kontrol gerçekleştirilmedi.

Gerçekleştirilen kontrolleri, kullanılan doğrulama yöntemlerini, tespit edilen eksiklikleri ve oluşturulan dokümantasyon dosyalarını raporla.



PDD-007-B geliştirmesine başlamadan önce geliştiricinin onayını bekle.
