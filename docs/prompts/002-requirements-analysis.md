# PDD-002 – ELEVORA Mobile Proje Kapsamı ve Gereksinim Analizi

## Projenin amacı

Geliştirmekte olduğumuz ELEVORA CRM web projesine entegre çalışan ELEVORA Mobile isimli bir mobil uygulama geliştireceğiz.

Mevcut web uygulamamız asansör firmalarının müşteri, asansör, bakım, arıza, görev ve personel yönetimi süreçlerini gerçekleştirmektedir. Mobil uygulamamız ise özellikle sahada çalışan personellerin bu süreçlere telefon üzerinden katılabilmesini sağlayacaktır.

Şirket yöneticileri web uygulamasından personellerine görev atayabilecek, saha personelleri mobil uygulama üzerinden kendilerine atanan görevleri gerçekleştirebilecek ve sahada elde edilen bilgiler web uygulamasına aktarılabilecektir.

Şirket yöneticileri de mevcut şirket hesaplarıyla mobil uygulamaya giriş yapabilecektir.

Amacımız birbirinden bağımsız iki CRM sistemi oluşturmak değil, aynı iş süreçlerini paylaşan bütünleşik bir web ve mobil uygulama geliştirmektir.

## 1. Mevcut proje yapımız

ELEVORA Mobile projemizde başlangıç kurulumu ve katmanlı mimari oluşturma işlemlerini tamamladık.

Frontend tarafında Flutter ve Dart, backend tarafında Spring Boot ve Java 17 kullanıyoruz. Veritabanı teknolojimiz PostgreSQL 17 olacaktır.

PDD-001 kapsamında oluşturduğumuz katmanlı mimari korunacaktır.

Mevcut ELEVORA CRM web projemizin bilgisayarımızdaki konumu:

`C:\crm Bitirme\CRM`

Web projemizin frontend tarafında React, backend tarafında Spring Boot ve Java 17 kullanılmaktadır. Mevcut CRM backend'i 8081 portunda çalışacak şekilde yapılandırılmıştır.

Bu aşamada yalnızca ELEVORA Mobile projesinin dokümantasyonunu hazırlayacağız. Mevcut CRM projesinde herhangi bir değişiklik yapılmayacaktır.

## 2. Mevcut CRM projemizden elde ettiğimiz teknik bilgiler

CRM projemizin Entity sınıflarını, SQL dosyalarını, Controller sınıflarını, servislerini, güvenlik yapısını ve frontend modüllerini inceleyen kaynak kod analizinden aşağıdaki sonuçları elde ettik.

Kaynak kodda 46 tablo oluşturma tanımı ve başlangıç SQL tanımı bulunmayan 13 Entity tablosu olmak üzere toplam 59 farklı tablo adı bulunmaktadır.

Bu sayı çalışan PostgreSQL veritabanı üzerinden doğrulanmış bir tablo sayısı değildir.

Mevcut sistemimizde şirket, kullanıcı, rol, müşteri, asansör, bakım, arıza, görev, görev kontrol listesi, görev dosyaları ve görev işlem geçmişi altyapıları bulunmaktadır.

Şirketler birbirlerinden `organizasyon_id` üzerinden ayrılmaktadır. JWT içerisindeki organizasyon ve kullanıcı bilgileri backend tarafında erişim kapsamının belirlenmesinde kullanılmaktadır.

Şirket yöneticisinin mevcut rol adı `yonetici` şeklindedir.

Personeller ayrı bir personel tablosunda değil, `kullanicilar` tablosunda tutulmaktadır.

Personel hesaplarında aşağıdaki alanlar bulunmaktadır:

- `access_type`
- `mobile_enabled`
- `saha_teknisyeni`
- `personel_eposta`
- `personel_unvan`
- `personel_uzmanlik`
- `ise_baslama`
- `aktif_mi`

Mevcut sistemde mobil erişim için personel kaydı oluşturulabilmektedir. Ancak mevcut `/api/auth/login` endpointi `MOBILE_ONLY` olarak sınıflandırılan hesapların girişine izin vermemektedir.

Bu nedenle mobil giriş ve yetkilendirme mekanizmasının geliştirilmesi gerekmektedir.

Mevcut CRM sistemimizde görev atama, görev kontrol listesi, saha notları, görev dosyaları, yönetici onayı ve işlem geçmişi bulunmaktadır.

Bakım modülünde planlama, teknisyen atama, kontrol listesi, malzeme kullanımı, bakım maliyetleri ve bakım tamamlama işlemleri bulunmaktadır.

Ancak doğrudan bakım kaydına bağlı fotoğraf, müşteri imzası ve bağımsız bakım onay mekanizması bulunmamaktadır.

Arıza ve destek taleplerinde fotoğraf, müdahale ve onay süreçleri bulunmaktadır.

Mobil uygulamayı geliştirirken mevcut iş süreçlerini mümkün olduğunca korumak ve gereksiz veri tekrarından kaçınmak istiyoruz.

Bu bilgilerin tamamı kaynak kod analizine dayanmaktadır. Çalışan veritabanı ve API davranışları daha sonraki entegrasyon aşamalarında ayrıca doğrulanacaktır.

## 3. Kullanıcı rolleri

Mobil uygulamamızda iki temel kullanıcı rolü bulunacaktır.

### 3.1. Şirket yöneticisi

Şirket yöneticisi yalnızca kendi şirketine ait kayıtları yönetebilecektir.

Şirket yöneticisinin gerçekleştirebileceği işlemler:

- Mevcut şirket hesabıyla giriş yapma.
- Şirketin saha operasyonlarına ilişkin özet bilgileri görüntüleme.
- Personelleri görüntüleme.
- Görev oluşturma ve personele görev atama.
- Şirkete ait bakım ve arıza kayıtlarını görüntüleme.
- Personellerin gerçekleştirdiği işlemleri takip etme.
- Onay bekleyen görevleri inceleme.
- Görevleri onaylama veya düzeltme için geri gönderme.
- Saha personellerinin yüklediği fotoğrafları görüntüleme.
- Müşteri imzalarını görüntüleme.
- Müşteri ve müşteriye bağlı asansör bilgilerini görüntüleme.
- Bildirimleri görüntüleme.
- Kendi profil bilgilerini yönetme.

Şirket yöneticisinin mobil uygulama üzerinden personel hesabı oluşturması, silmesi veya mobil erişim ayarlarını değiştirmesi bu aşamada kesinleştirilmemiştir.

### 3.2. Saha personeli

Saha personeli şirket yöneticisi tarafından kendisine tanımlanan hesapla giriş yapacaktır.

Saha personelinin gerçekleştirebileceği işlemler:

- Kendi hesabıyla giriş yapma.
- Kendisine atanan görevleri görüntüleme.
- Görev detaylarını inceleme.
- Görevle ilişkili müşteri ve asansör bilgilerini görüntüleme.
- Kendisine atanan bakım ve arıza işlemlerini görüntüleme.
- Görevi başlatma.
- Bakım kontrol listesini doldurma.
- Yapılan işlemleri ve tespit edilen sorunları kaydetme.
- Kullanılan malzemeleri kaydetme.
- Telefon kamerasıyla fotoğraf çekme.
- Galeriden fotoğraf seçme.
- İlgili göreve veya operasyon kaydına fotoğraf ekleme.
- Müşteri imzası alma.
- Görevi yönetici onayına gönderme.
- Düzeltme için geri gönderilen görevleri yeniden düzenleme.
- Kendi tamamladığı görevleri görüntüleme.
- Bildirimleri görüntüleme.
- Kendi profil bilgilerini yönetme.

Saha personeli başka bir personele ait görevi görüntüleyemeyecek veya değiştiremeyecektir.

Saha personeli kendisine görev atayamayacak, başka bir personele görev atayamayacak ve kendi görevini yönetici adına onaylayamayacaktır.

## 4. Fonksiyonel gereksinimler

Fonksiyonel gereksinimleri aşağıdaki modüllere göre düzenle.

Her gereksinime benzersiz ve değişmeyecek bir gereksinim kimliği ver.

Kimlik formatı `FR-001`, `FR-002` şeklinde olmalıdır.

### Kimlik doğrulama

- Şirket yöneticisi mevcut şirket hesabıyla giriş yapabilmelidir.
- Saha personeli kendisine tanımlanan mobil hesapla giriş yapabilmelidir.
- Mobil erişimi kapatılmış saha personeli giriş yapamamalıdır.
- Pasif kullanıcılar ve pasif şirketler sisteme erişememelidir.
- Kullanıcı rolüne uygun ana sayfaya yönlendirilmelidir.
- Kullanıcı güvenli şekilde çıkış yapabilmelidir.
- Geçersiz veya süresi dolmuş oturumlar güvenli şekilde yönetilmelidir.

### Ana sayfa

- Şirket yöneticisi şirketinin görev, bakım, arıza ve onay bekleyen işlem özetlerini görüntüleyebilmelidir.
- Saha personeli kendisine atanan görevlerin özetini görüntüleyebilmelidir.
- Görev durumları ve öncelikleri görüntülenebilmelidir.
- Ana sayfadaki bilgiler gerçek backend verilerine dayanmalıdır.

### Görev yönetimi

- Şirket yöneticisi görev oluşturabilmelidir.
- Şirket yöneticisi görevi uygun personele atayabilmelidir.
- Görevler müşteri, asansör, bakım veya destek kaydıyla ilişkilendirilebilmelidir.
- Saha personeli yalnızca kendisine atanan görevleri görüntüleyebilmelidir.
- Görev detayları görüntülenebilmelidir.
- Görevler durum, öncelik ve tarih bilgilerine göre filtrelenebilmelidir.
- Saha personeli kendisine atanan görevi başlatabilmelidir.
- Görev kontrol listesi doldurulabilmelidir.
- Yapılan işlemler ve saha notları kaydedilebilmelidir.
- Göreve dosya ve fotoğraf eklenebilmelidir.
- Görev yönetici onayına gönderilebilmelidir.
- Yönetici görevi onaylayabilmeli veya düzeltme için geri gönderebilmelidir.
- Görev işlem geçmişi görüntülenebilmelidir.

Mevcut CRM görev durumları korunmalıdır:

`acik`, `atandi`, `devam_ediyor`, `onay_bekliyor`, `duzeltme_bekliyor`, `tamamlandi`, `sorun_devam_ediyor`, `kapatildi`, `iptal_edildi`.

Mevcut görev öncelikleri korunmalıdır:

`dusuk`, `orta`, `yuksek`, `kritik`.

Bu aşamada yeni görev durumu veya yeni öncelik değeri tanımlanmayacaktır.

### Bakım yönetimi

- Yönetici şirketine ait bakım kayıtlarını görüntüleyebilmelidir.
- Saha personeli kendisine atanan bakım kayıtlarını görüntüleyebilmelidir.
- Bakımla ilişkili müşteri ve asansör bilgileri görüntülenebilmelidir.
- Bakımın planlanan tarihi ve mevcut durumu görüntülenebilmelidir.
- Bakım kontrol listesi doldurulabilmelidir.
- Yapılan bakım işlemleri kaydedilebilmelidir.
- Tespit edilen sorunlar ve teknisyen notları kaydedilebilmelidir.
- Kullanılan malzemelerin adı ve miktarı kaydedilebilmelidir.
- Bakım sırasında fotoğraf eklenebilmelidir.
- Bakım işlemi için müşteri imzası alınabilmelidir.
- Bakım sonuçları web uygulamasına aktarılabilmelidir.
- Yetkili kullanıcılar bakım geçmişini görüntüleyebilmelidir.

Mevcut bakım durumları ve form yapısı dikkate alınmalıdır.

Bakım onayının mevcut görev onayı üzerinden mi yoksa ayrı bir bakım onay mekanizması üzerinden mi gerçekleştirileceği sonraki veri modeli tasarımında kesinleştirilecektir.

### Arıza ve destek talepleri

- Şirket yöneticisi şirketine ait arıza ve destek taleplerini görüntüleyebilmelidir.
- Saha personeli kendisine atanan arıza kayıtlarını görüntüleyebilmelidir.
- Arıza detayları ve ilişkili asansör bilgileri görüntülenebilmelidir.
- Saha personeli gerçekleştirdiği müdahaleleri kaydedebilmelidir.
- Arıza öncesi ve sonrası fotoğraflar eklenebilmelidir.
- Müdahale sonucu ve açıklamalar kaydedilebilmelidir.
- Mevcut CRM destek talebi iş akışı korunmalıdır.

### Müşteri ve asansör bilgileri

- Şirket yöneticisi kendi şirketine ait müşterileri görüntüleyebilmelidir.
- Müşteri detayından müşteriye bağlı asansörler görüntülenebilmelidir.
- Asansör detay bilgileri ve mevcut fotoğrafları görüntülenebilmelidir.
- Saha personeli yalnızca kendisine atanan işlemlerle ilişkili müşteri ve asansör bilgilerine erişebilmelidir.

Asansörler bağımsız bir ana menü modülü olarak değil, müşteri ve ilgili saha operasyonu detayları üzerinden erişilebilir olacaktır.

### Fotoğraf ve müşteri imzası

- Kullanıcı telefon kamerasıyla fotoğraf çekebilmelidir.
- Kullanıcı cihaz galerisinden fotoğraf seçebilmelidir.
- Fotoğraf yükleme sırasında dosya türü ve boyutu doğrulanmalıdır.
- Fotoğraflar ilgili operasyon kaydıyla ilişkilendirilmelidir.
- Müşteri mobil cihazın dokunmatik ekranı üzerinden imza verebilmelidir.
- İmza kaydı ilgili bakım veya operasyonla ilişkilendirilmelidir.
- İmza ve fotoğraflar yalnızca yetkili kullanıcılar tarafından görüntülenebilmelidir.

İmza, saha hizmetinin teslim veya işlem teyidi amacıyla kullanılacaktır. Nitelikli elektronik imza veya hukuki geçerliliği garanti edilen dijital imza olarak tanımlanmayacaktır.

### Bildirimler

- Saha personeli yeni görev atamalarına ilişkin bildirimleri görüntüleyebilmelidir.
- Saha personeli görev onayı veya düzeltme taleplerini görüntüleyebilmelidir.
- Şirket yöneticisi onay bekleyen işlemlere ilişkin bildirimleri görüntüleyebilmelidir.

Push bildirim teknolojisi ve bildirimlerin saklama modeli sonraki aşamada belirlenecektir.

### Profil

- Kullanıcı kendi profil bilgilerini görüntüleyebilmelidir.
- Kullanıcı kendisine izin verilen profil alanlarını güncelleyebilmelidir.
- Kullanıcı güvenli parola değiştirme işlemini gerçekleştirebilmelidir.

## 5. Fonksiyonel olmayan gereksinimler

Fonksiyonel olmayan gereksinimlere `NFR-001`, `NFR-002` biçiminde benzersiz kimlikler ver.

Aşağıdaki gereksinimleri dokümante et:

- Flutter frontend ve Spring Boot backend katmanlı mimariye uygun geliştirilecektir.
- Mobil uygulama Android cihazlarda çalışacaktır.
- Arayüz farklı mobil ekran boyutlarına uyum sağlayacaktır.
- Frontend doğrudan PostgreSQL veritabanına bağlanmayacaktır.
- Veri iletişimi REST API üzerinden gerçekleştirilecektir.
- Üretim ortamındaki iletişim HTTPS üzerinden gerçekleştirilecektir.
- Kullanıcı parolaları açık metin olarak saklanmayacaktır.
- Mobil oturum bilgileri güvenli cihaz depolamasında saklanacaktır.
- Backend tarafında kimlik doğrulama ve yetkilendirme yapılacaktır.
- Şirketler arasında veri izolasyonu sağlanacaktır.
- Kullanıcıya yalnızca yetkili olduğu kayıtlar sunulacaktır.
- Hatalı veya eksik girişler hem frontend hem backend tarafında doğrulanacaktır.
- Ağ bağlantısı hatalarında kullanıcıya anlaşılır hata mesajları gösterilecektir.
- Veri yükleme işlemlerinde yükleniyor durumu gösterilecektir.
- Boş veri durumları uygun şekilde yönetilecektir.
- Başarısız işlemler kullanıcıya başarılı olarak gösterilmeyecektir.
- Eşzamanlı veri güncellemelerinde mevcut sürüm kontrol mekanizmaları dikkate alınacaktır.
- Hassas bilgiler uygulama loglarına yazılmayacaktır.
- Fotoğraf, imza ve kişisel verilerin işlenmesinde KVKK gereksinimleri dikkate alınacaktır.
- Geliştirilen işlevler test edilebilir olacaktır.
- Kullanılan PDD promptları özgün halleriyle saklanacaktır.

Henüz ölçülmemiş performans değerlerini gerçekleşmiş sonuç olarak yazma. Performans hedefleri ve ölçüm koşulları sonraki aşamada kesinleştirilecektir.

## 6. Veri gereksinimleri

Veri gereksinimlerine `DR-001`, `DR-002` biçiminde benzersiz kimlikler ver.

Mevcut CRM sisteminden mobil uygulamada kullanılabilecek 15 temel tablo belirledik.

1. `organizasyonlar`
2. `kullanicilar`
3. `roller`
4. `kullanici_rolleri`
5. `musteriler`
6. `asansorler`
7. `asansor_fotograflari`
8. `bakimlar`
9. `destek_talepleri`
10. `destek_islemleri`
11. `destek_fotograflari`
12. `gorevler`
13. `gorev_kontrolleri`
14. `gorev_islemleri`
15. `gorev_dosyalari`

Bu tablolar mevcut CRM kaynak kodundan tespit edilen ortak veri modeli adaylarıdır.

Bu aşamada bu tabloları yeniden oluşturma. Entity, Repository veya SQL migration dosyası yazma.

Ortak CRM tablolarının akademik 15 tablo gereksinimine dahil edilip edilemeyeceği henüz kesinleştirilmemiştir.

Mobil uygulamanın ihtiyaçlarına göre aşağıdaki ek veri yapıları sonraki aşamada değerlendirilecektir:

- Mobil oturum kayıtları.
- Bakım fotoğrafları.
- Müşteri imzaları.
- Bakım onay geçmişi.
- Mobil bildirim kayıtları.

Bunları mevcut CRM tabloları olarak gösterme. Henüz oluşturulmamış veri modeli adayları olarak belirt.

Veri gereksinimlerinde aşağıdaki kuralları dikkate al:

- Her şirket kullanıcısı ilgili organizasyonla ilişkilendirilmelidir.
- Her müşteri ilgili şirkete ait olmalıdır.
- Her asansör ilgili müşteriye bağlı olmalıdır.
- Bakım kayıtları ilgili müşteri, asansör ve teknisyenle ilişkilendirilmelidir.
- Görevler ilgili şirket ve atanmış kullanıcıyla ilişkilendirilmelidir.
- Görev kontrol listesi maddeleri ilgili görevle ilişkilendirilmelidir.
- Görev dosyaları ilgili görevle ilişkilendirilmelidir.
- Arıza fotoğrafları ilgili destek kaydıyla ilişkilendirilmelidir.
- İmza kayıtları ilgili operasyonla ilişkilendirilmelidir.
- İşlem geçmişinde işlemi gerçekleştiren kullanıcı ve işlem zamanı tutulmalıdır.
- Şirketler arasında geçersiz veri ilişkileri oluşturulmamalıdır.
- Web ve mobil uygulamalar aynı iş kaydını farklı ve çakışan kayıtlar olarak oluşturmamalıdır.

## 7. İş kuralları

İş kurallarına `BR-001`, `BR-002` biçiminde benzersiz kimlikler ver.

- Şirket yöneticisi yalnızca kendi şirketine ait verileri yönetebilir.
- Saha personeli yalnızca kendisine atanan operasyonlara erişebilir.
- Kullanıcı rolü frontend tarafından belirlenemez; backend tarafından doğrulanmalıdır.
- Şirket kimliği güvenilir oturum bilgileri üzerinden belirlenmelidir.
- İstek içerisinde gönderilen şirket kimliği tek başına yetkilendirme için kullanılamaz.
- Pasif kullanıcılar işlem gerçekleştiremez.
- Mobil erişimi kapalı personeller mobil sisteme erişemez.
- Görev durumları mevcut CRM iş akışına uygun şekilde değiştirilir.
- Zorunlu kontrol listesi maddeleri tamamlanmadan ilgili görev onaya gönderilemez.
- Saha personeli kendi görevini yönetici adına onaylayamaz.
- Yönetici tarafından düzeltmeye gönderilen işlemler yetkili saha personeli tarafından yeniden düzenlenebilir.
- Görev durum değişiklikleri işlem geçmişine kaydedilir.
- Tamamlanan ve kapatılan kayıtların değiştirilmesi mevcut CRM iş kurallarına uygun olmalıdır.
- Fotoğraf ve imza kayıtları ilişkisiz şekilde saklanamaz.
- Web ve mobil uygulamalar arasında veri tutarlılığı korunmalıdır.

## 8. Proje kapsamı dışında kalan işlemler

Mobil uygulamamızın ilk sürümünde aşağıdaki işlemler kapsam dışında tutulacaktır:

- Süper admin yönetim paneli.
- Yeni şirket oluşturma.
- Platform lisans ve abonelik yönetimi.
- Şirket ödeme ve faturalama yönetimi.
- Satış fırsatları.
- Teklif ve sözleşme yönetimi.
- WhatsApp entegrasyonu.
- Yapay zekâ destekli müşteri kaybı analizi.
- Bağımsız depo ve stok hareketi yönetimi.

Çevrimdışı veri yazma ve otomatik senkronizasyon, çoklu personel görev ataması ve bağımsız iş emri modülü henüz kesinleştirilmemiştir.

## 9. Teknik mimari kararları

Mevcut CRM sistemi müşteri, asansör, bakım, arıza ve görev verilerinin ana kaynağıdır.

Mobil uygulama için ayrı Spring Boot proje iskeletimiz bulunmaktadır.

Ancak mevcut CRM backend'inin doğrudan genişletilmesi, mobil backend'in CRM backend ile REST API üzerinden haberleşmesi veya farklı bir entegrasyon yaklaşımının kullanılması henüz kesinleştirilmemiştir.

Bu aşamada iki backend'i aynı veritabanına bağlama.

Mevcut CRM veritabanını kopyalama.

Yeni bir kimlik doğrulama sistemi oluşturma.

Mevcut CRM kaynak kod analizinde doğrudan mevcut CRM backend'inin genişletilmesi önerilmiştir. Bu öneri nihai mimari karar olarak kabul edilmemelidir.

Entegrasyon mimarisi veri modeli ve teknik tasarım aşamasında ayrıca değerlendirilecektir.

## 10. Oluşturulacak dokümantasyon

Mevcut ELEVORA Mobile proje dizinini ve PDD-001 kapsamında oluşturulan dokümantasyonu incele.

Aşağıdaki dosyaları oluştur:

- `docs/01-project-overview.md`
- `docs/02-functional-requirements.md`
- `docs/03-non-functional-requirements.md`
- `docs/04-data-requirements.md`
- `docs/05-business-rules.md`
- `docs/06-user-roles-and-permissions.md`
- `docs/07-requirements-traceability.md`
- `docs/08-crm-integration-analysis.md`

Her dokümanın içeriği kendi konusu ile sınırlı olmalıdır.

Mevcut `docs/architecture/README.md` dosyasını koru.

`docs/08-crm-integration-analysis.md` içerisinde mevcut CRM sisteminden elde edilen bulguları, eksiklikleri, ortak veri modeli adaylarını ve henüz kesinleştirilmemiş entegrasyon kararlarını açıkla.

Dokümanları Türkçe hazırla. Teknik sınıf, tablo, alan ve endpoint isimlerini özgün biçimlerinde koru.

Akademik proje dokümantasyonuna uygun, sade ve anlaşılır bir anlatım kullan. Gereksiz tekrarlar, süslü ifadeler, pazarlama dili ve doğrulanmamış teknik iddialar kullanma.

## 11. Gereksinim izlenebilirliği

Her gereksinim için aşağıdaki bilgileri belirle:

- Gereksinim kimliği.
- Gereksinim açıklaması.
- İlgili modül.
- İlgili kullanıcı rolü.
- Kabul kriteri.
- İlişkili veri gereksinimi.
- İlişkili iş kuralı.
- Gerçekleştirme durumu.
- İlgili PDD promptu.
- İlgili test senaryosu.

Henüz geliştirilmeyen işlevlerin durumunu `Planlandı` olarak belirt.

Henüz oluşturulmamış API, sınıf, migration veya test dosyalarına gerçek dosyaymış gibi referans verme.

Test senaryoları için ileride kullanılabilecek kimlikler tanımlanabilir ancak testlerin yazıldığı veya başarılı olduğu iddia edilmemelidir.

Gereksinim kimliklerini dokümanlar arasında tutarlı kullan.

## 12. PDD prompt arşivi

Bu prompt PDD-002 olarak arşivlenecektir.

Promptun tamamını hiçbir bölümünü değiştirmeden, özetlemeden veya çıkarmadan aşağıdaki dosyaya kaydet:

`docs/prompts/002-requirements-analysis.md`

Dosyayı UTF-8 biçiminde oluştur.

Mevcut `docs/prompts/README.md` indeksine PDD-002 kaydını ekle.

İndekste promptun amacı, ilgili dokümanlar ve tamamlanma durumu yer almalıdır.

PDD-001 özgün prompt dosyasını değiştirme.

Ana `README.md` dosyasına yeni gereksinim dokümanlarına ulaşılabilecek bağlantılar ekle.

AGENTS.md içerisinde bulunan mevcut geliştirme kurallarını koru.

## 13. Bu aşamada yapılmayacak işlemler

Bu aşama yalnızca proje kapsamı ve gereksinim dokümantasyonu içindir.

- Flutter ekranı oluşturma.
- Dart iş mantığı yazma.
- Java sınıfı oluşturma.
- Controller, Service veya Repository geliştirme.
- Entity sınıfı oluşturma.
- Veritabanı oluşturma.
- SQL migration yazma veya çalıştırma.
- Yeni bağımlılık ekleme.
- Mevcut CRM projesini değiştirme.
- Authentication mekanizması geliştirme.
- Kullanıcı arayüzü tasarlama.
- Git commit veya push yapma.

Kullanıcı tarafından kesinleştirilmemiş kararları kendiliğinden uygulama.

## 14. Kabul kriterleri

PDD-002 aşağıdaki koşullar sağlandığında tamamlanmış kabul edilecektir:

1. Belirtilen sekiz gereksinim dokümanı oluşturulmuş olmalıdır.
2. Şirket yöneticisi ve saha personeli rolleri açıkça tanımlanmış olmalıdır.
3. Fonksiyonel gereksinimler benzersiz FR kimliklerine sahip olmalıdır.
4. Fonksiyonel olmayan gereksinimler benzersiz NFR kimliklerine sahip olmalıdır.
5. Veri gereksinimleri benzersiz DR kimliklerine sahip olmalıdır.
6. İş kuralları benzersiz BR kimliklerine sahip olmalıdır.
7. Gereksinim izlenebilirlik tablosu oluşturulmuş olmalıdır.
8. Mevcut CRM özellikleri ile gelecekte geliştirilecek özellikler birbirinden ayrılmış olmalıdır.
9. Ortak veri modeli adayları mevcut tablo isimleriyle belgelenmiş olmalıdır.
10. Kesinleştirilmemiş teknik kararlar açıkça belirtilmiş olmalıdır.
11. PDD-002 promptu eksiksiz arşivlenmiş olmalıdır.
12. PDD arşiv indeksi ve ana README güncellenmiş olmalıdır.
13. Mevcut uygulama kaynak kodları değiştirilmemiş olmalıdır.
14. PDD-001 arşiv dosyası korunmuş olmalıdır.
15. Mevcut CRM projesine müdahale edilmemiş olmalıdır.

## 15. İşlem sonu raporu

İşlem tamamlandığında aşağıdaki bilgileri raporla:

- Oluşturulan dokümanlar.
- Güncellenen dokümanlar.
- Toplam fonksiyonel gereksinim sayısı.
- Toplam fonksiyonel olmayan gereksinim sayısı.
- Toplam veri gereksinimi sayısı.
- Toplam iş kuralı sayısı.
- Gereksinim izlenebilirliği kontrol sonucu.
- PDD-002 arşiv dosyasının konumu.
- Kabul kriterlerinin gerçekleşme durumu.
- Kesinleştirilmesi gereken kararlar.
- Karşılaşılan sorunlar.

Yalnızca dokümantasyon işlemlerini gerçekleştir ve sonraki geliştirme talimatını bekle.