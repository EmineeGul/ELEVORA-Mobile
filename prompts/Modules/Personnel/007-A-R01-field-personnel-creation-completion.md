# PDD-007-A-R01 – Eksik Saha Personeli Oluşturma İşleminin Tamamlanması

## 1. Tespit edilen eksiklik

PDD-007-A-V01 doğrulama çalışması sonucunda Ahmet Yılmaz isimli saha personeli hesabının CRM veritabanında oluşturulmadığı belirlenmiştir.



PDD-007-A kapsamında başlatılan ancak tamamlanmayan personel oluşturma işlemini tamamla.



Öncelikle PDD-007-A geliştirme promptunu ve PDD-007-A-V01 doğrulama sonuçlarını oku.

## 2. Oluşturulacak personel

- Adı: Ahmet
- Soyadı: Yılmaz
- E-posta: [aycrmjwttestorganization@gmail.com](mailto:aycrmjwttestorganization@gmail.com)
- Organizasyon: CRM JWT Test Organization
- Mevcut şirket yöneticisi: [jwt-test@crm.example.invalid](mailto:jwt-test@crm.example.invalid)
- Unvan: Saha Teknisyeni
- Uzmanlık: Asansör Bakım ve Teknik Servis
- Durum: Aktif
- Mobil erişim: Açık
- Web erişimi: Kapalı
- Hedef mobil rol: FIELD_PERSONNEL

Başlangıç parolasını geliştiriciden güvenli ve maskeli çalışma zamanı girdisiyle al.

## 3. Onaylanmış erişim kararı

CRM'nin mevcut MOBILE_ONLY erişim politikası ve saha_teknisyeni=true temsili yeterlidir.



Bu karar geliştirici tarafından onaylanmıştır.

- Ayrı bir CRM teknisyen rolü oluşturma.
- Mevcut personel oluşturma servisini kullan.
- CRM kaynak kodundaki erişim türleriyle veritabanındaki fiziksel değerlerin doğru eşleşmesini sağla.
- Mevcut şirket yöneticisinin bilgilerini ve yetkilerini değiştirme.
- Yeni organizasyon oluşturma.
- Personeli mevcut şirket yöneticisiyle aynı organizasyona bağla.

## 4. Uygulama

Gerekirse CRM backend uygulamasını 8081 portunda mevcut yapılandırmasıyla başlat.



Mevcut şirket yöneticisinin yetkilendirilmiş personel oluşturma API'sini veya mevcut uygulama servisini kullanarak personel hesabını gerçekten oluştur.



Gerekli yönetici ve personel parolalarını geliştiriciden güvenli çalışma zamanı girdisiyle al.



Doğrudan SQL INSERT ile uygulamanın iş kurallarını atlama.



Yalnızca analiz yaparak işlemi sonlandırma. Gerekli koşullar sağlanıyorsa personel kaydının gerçekten oluşturulmasını tamamla.



Bir engelle karşılaşırsan güvenlik kurallarını atlamadan engeli açıkça raporla.

## 5. Doğrulama

Personel oluşturulduktan sonra aşağıdaki kontrolleri gerçekleştir:

- Kullanıcı veritabanında gerçekten mevcut mu?
- Doğru organizasyona bağlı mı?
- Kullanıcı aktif mi?
- Mobil erişim açık mı?
- Web erişimi kapalı mı?
- Saha teknisyeni özelliği aktif mi?
- Parola mevcut CRM PasswordEncoder mekanizmasıyla doğrulanıyor mu?
- Zorunlu parola değişikliği durumu nedir?
- Yönetici yetkisi bulunmadığı doğrulandı mı?
- E-posta adresi benzersiz mi?
- Mevcut şirket yöneticisinin erişimi korundu mu?

PDD-007-A kapsamında tanımlanan test senaryolarını gerçekleştir ve sonuçlarını güncelle.

## 6. PDD dokümantasyonu

Bu promptu eksiksiz olarak aşağıdaki dosyaya kaydet:



`prompts/Modules/Personnel/007-A-R01-field-personnel-creation-completion.md`



PDD-007-A kapsamında oluşturulması gereken eksik dokümantasyon dosyalarını tamamla.



Ayrıca aşağıdaki revizyon sonuç dosyasını oluştur:



`docs/modules/authentication/14-field-personnel-creation-revision-results.md`



Prompt indeksini ve gereksinim izlenebilirliği belgesini güncelle.



Önceki promptları ve geçmiş doğrulama sonuçlarını değiştirme. Önceki başarısız doğrulama kaydı tarihsel kanıt olarak korunmalıdır.



Parola, parola hashleri, JWT anahtarları veya tokenları dokümantasyona yazma.

## 7. Kapsam sınırları

- Mobil veritabanına manuel kullanıcı ekleme.
- Sahte mobil giriş mekanizması oluşturma.
- CRM mobil kimlik doğrulama uçlarını henüz geliştirme.
- Flutter ekranlarını değiştirme.
- Gereksiz migration veya rol oluşturma.
- Git commit veya push işlemi yapma.

## 8. Sonuç raporu

Personel oluşturma işleminin tamamlanıp tamamlanmadığını, kullanıcı ID değerini, organizasyon ID değerini, erişim durumunu, gerçekleştirilen testleri ve oluşturulan dokümantasyon dosyalarını raporla.



Personel hesabı gerçekten oluşturulmadan PDD-007-A aşamasını tamamlanmış olarak işaretleme.



PDD-007-B geliştirmesine başlamadan önce geliştiricinin onayını bekle.
