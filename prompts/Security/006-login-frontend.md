# PDD-006 – ELEVORA Mobile Flutter Giriş Ekranı Geliştirmesi

## 1. Amaç ve kapsam

ELEVORA Mobile uygulamasının giriş ekranının, proje sahibi tarafından sağlanan ve onaylanan referans tasarıma uygun şekilde Flutter ve Dart kullanılarak geliştirilmesi.

Bu aşamada yalnızca giriş ekranı, ortak görsel tasarım altyapısı ve mevcut authentication backend'iyle iletişim kuracak frontend altyapısı geliştirilecektir.

Referans olarak verilen ekran görüntüsü, görsel tasarımın temel kaynağıdır. Tasarımı yeniden yorumlama veya alternatif bir tasarım oluşturma.

## 2. Mevcut proje altyapısı

- Proje adı: ELEVORA Mobile
- Proje dizini: `C:\Mobil\ELEVORA Mobile`
- Frontend: Flutter
- Flutter sürümü: 3.44.5
- Dart sürümü: 3.12.2
- Backend: Spring Boot 4.0.10
- Java: 17
- Veritabanı: PostgreSQL 17.9
- Backend portu: 8082
- Flutter proje adı: `elevora_mobile`
- Android uygulama kimliği: `com.elevora.elevora_mobile`

Mevcut katmanlı mimari korunacaktır.

## 3. Geliştirme öncesi inceleme

Kod yazmaya başlamadan önce aşağıdaki dosyaları ve dizinleri incele:

- `AGENTS.md`
- `README.md`
- `docs/architecture/README.md`
- `docs/02-functional-requirements.md`
- `docs/03-non-functional-requirements.md`
- `docs/05-business-rules.md`
- `docs/06-user-roles-and-permissions.md`
- `docs/07-requirements-traceability.md`
- `docs/modules/authentication/` altındaki bütün dokümanlar
- PDD-001 ile PDD-005 arasındaki prompt arşivleri
- PDD-005-R01 revizyon dokümanı
- Flutter `pubspec.yaml` dosyası
- Mevcut Flutter `lib/` dizini
- Mevcut Flutter `assets/` dizini
- Backend authentication controller ve DTO sınıfları

API alanlarını, veri tiplerini ve hata cevaplarını tahmin etme. Mevcut backend sözleşmesini esas al.

## 4. Referans tasarımın korunması

Proje sahibi tarafından sağlanan giriş ekranı görselini incele.

Aşağıdaki özellikleri referans görsele mümkün olduğunca sadık şekilde uygula:

- Logo konumu ve büyüklüğü.
- ELEVORA Mobile ürün adı.
- Turkuaz vurgu çizgisi.
- Karşılama başlığı.
- Açıklama metni.
- E-posta giriş alanı.
- Şifre giriş alanı.
- Giriş alanlarının ikonları.
- Beni Hatırla onay kutusu.
- Şifremi Unuttum bağlantısı.
- Giriş Yap butonu.
- Destek ve iletişim alanı.
- Kurumsal alt bilgi.
- Renkler, hizalamalar ve boşluklar.

Referans görselin dışındaki koyu renkli tasarım çalışma alanını, telefon çerçevesini veya Stitch başlığını uygulama arayüzüne dahil etme.

Referans ekran görüntüsünü tek parça bir arka plan resmi olarak kullanma. Bütün arayüzü gerçek, etkileşimli Flutter widget'larıyla oluştur.

## 5. Kurumsal renk paleti

Aşağıdaki renkleri ortak tema ve renk sabitleri üzerinden yönet:

| Renk | HEX |
|---|---|
| Ana kurumsal renk | #102D4F |
| İkincil kurumsal renk | #008F91 |
| Beyaz | #FFFFFF |
| Açık arka plan | #F5F7FA |
| Ana metin | #102D4F |
| İkincil metin | #64748B |
| Giriş alanı kenarlığı | #E2E8F0 |
| Hata rengi | #DC2626 |

Açık tema kullanılacaktır.

Mor renk, yoğun gölge, renk geçişi, cam efekti ve gereksiz dekoratif bileşenler kullanılmayacaktır.

Renk değerlerini farklı widget'lar içerisinde tekrar tekrar tanımlama.

## 6. Logo kullanımı

Mevcut resmi ELEVORA logosunu kullan.

- Logoyu yeniden tasarlama.
- Renklerini değiştirme.
- En-boy oranını bozma.
- Logoyu kırpma veya esnetme.
- Alternatif logo üretme.
- Referans ekran görüntüsünden düşük kaliteli logo kesip kullanma.

Orijinal logo dosyası mevcutsa `assets/images/` dizininden kullan ve `pubspec.yaml` içerisinde tanımla.

Orijinal logo dosyası mevcut değilse proje sahibine bildir. Kendiliğinden farklı bir logo oluşturma veya internetten logo indirme.

Logo yatay olarak ortalanmalı ve yaklaşık 260–290 mantıksal piksel genişliğinde olmalıdır. Küçük ekranlarda kullanılabilir genişliğe göre ölçeklenmelidir.

Logonun altında ortalanmış şekilde `ELEVORA Mobile` metni ve referans görseldeki küçük turkuaz vurgu çizgisi bulunmalıdır.

## 7. Ekran yerleşimi

Referans ekran boyutu 390 × 844 mantıksal pikseldir.

Ancak uygulama sabit ekran boyutuna bağımlı olmamalıdır.

Ekran yukarıdan aşağıya şu sırayla oluşturulmalıdır:

1. Kurumsal logo.
2. ELEVORA Mobile ürün adı.
3. Turkuaz vurgu çizgisi.
4. Hoş Geldiniz başlığı.
5. Açıklama metni.
6. E-posta giriş alanı.
7. Şifre giriş alanı.
8. Beni Hatırla ve Şifremi Unuttum satırı.
9. Giriş Yap butonu.
10. Destek ve iletişim alanı.
11. Kurumsal alt bilgi.

Ekranın sağ ve sol taraflarında yaklaşık 24 mantıksal piksel boşluk bırak.

8 piksel tabanlı tutarlı bir boşluk sistemi kullan.

Logo ve marka alanı ortalanmış olmalıdır. Karşılama başlığı, açıklama ve form alanları sola hizalanmalıdır.

Destek alanı ve kurumsal alt bilgi ortalanmalıdır.

Geniş ekranlarda formun gereksiz şekilde yatay büyümesini önle.

Giriş ekranında AppBar, Drawer, BottomNavigationBar veya NavigationBar bulunmamalıdır.

## 8. Karşılama alanı

Başlık:

**Hoş Geldiniz**

Açıklama:

Hesabınıza giriş yaparak görevlerinizi ve bakım süreçlerinizi yönetin.

Başlık yaklaşık 28 mantıksal piksel, kalın ve koyu lacivert olmalıdır.

Açıklama yaklaşık 14 mantıksal piksel, ikincil metin renginde olmalıdır.

Metinler referans tasarımdaki hizalamayı korumalıdır.

## 9. E-posta giriş alanı

Alan başlığı:

E-posta Adresi

Yer tutucu:

E-posta adresinizi giriniz

Özellikler:

- TextFormField kullan.
- Sol tarafta çizgisel e-posta ikonu.
- Beyaz arka plan.
- Açık gri kenarlık.
- Yaklaşık 54–56 piksel yükseklik.
- 10–12 piksel köşe yuvarlaklığı.
- Odaklanıldığında turkuaz kenarlık.
- E-posta klavyesi.
- Otomatik büyük harf kullanımının engellenmesi.
- Uygun autofill desteği.
- Boş değer kontrolü.
- E-posta biçimi kontrolü.

Türkçe validasyon mesajları:

- E-posta adresinizi giriniz.
- Geçerli bir e-posta adresi giriniz.

E-posta alanındaki gereksiz baş ve son boşlukları temizle.

## 10. Şifre giriş alanı

Alan başlığı:

Şifre

Yer tutucu:

Şifrenizi giriniz

Özellikler:

- TextFormField kullan.
- Sol tarafta çizgisel kilit ikonu.
- Sağ tarafta şifre gösterme ve gizleme ikonu.
- Şifre varsayılan olarak gizlenmelidir.
- Göz ikonuna basıldığında şifre görünürlüğü değişmelidir.
- Beyaz arka plan.
- Açık gri kenarlık.
- E-posta alanıyla aynı yükseklik ve köşe yapısı.
- Güvenli şifre girişi.
- Otomatik düzeltme ve kelime önerilerinin kapatılması.
- Uygun autofill desteği.

Şifre boş bırakıldığında:

Şifrenizi giriniz.

mesajını göster.

Mevcut CRM giriş sözleşmesinde bulunmayan yeni parola uzunluğu veya karmaşıklık kuralı oluşturma.

Giriş sırasında kullanıcının parolasını değiştirme veya trim etme.

## 11. Beni Hatırla ve Şifremi Unuttum

Şifre alanının altında yatay bir Row oluştur.

Sol tarafta:

- Checkbox.
- Beni Hatırla metni.

Sağ tarafta:

- Turkuaz renkli Şifremi Unuttum bağlantısı.

Checkbox başlangıçta seçili olmamalıdır.

Beni Hatırla seçeneği yalnızca e-posta adresinin cihazda hatırlanmasını sağlayacaktır.

- Kullanıcı parolasını saklama.
- Beni Hatırla seçeneği nedeniyle backend token sürelerini değiştirme.
- Seçenek kaldırıldığında hatırlanan e-posta bilgisini temizle.
- Kullanıcıya ait hassas bilgileri açık metin olarak saklama.

Şifremi Unuttum işlemi için mevcut backend'de doğrulanmış bir parola sıfırlama endpoint'i bulunmuyorsa yeni veya sahte endpoint oluşturma.

Bu durumda kullanıcıya aşağıdaki açıklamayı göster:

“Şifrenizi sıfırlamak için şirket yöneticinizle iletişime geçiniz.”

Ayrı bir şifre sıfırlama ekranı geliştirme.

## 12. Giriş Yap butonu

Buton metni:

Giriş Yap

Referans görseldeki gibi metnin sağ tarafında küçük bir sağ ok ikonu kullan.

Buton özellikleri:

- Arka plan: #102D4F
- Metin: #FFFFFF
- Yazı boyutu: 16
- Yazı kalınlığı: SemiBold
- Yükseklik: Yaklaşık 54–56
- Köşe yuvarlaklığı: 12
- Form genişliğinin tamamını kaplamalıdır.
- Yoğun gölge kullanılmamalıdır.

Aşağıdaki durumları destekle:

- Normal durum.
- Basılma durumu.
- Yükleniyor durumu.
- Devre dışı durum.

Giriş isteği devam ederken butonu devre dışı bırak ve uygun bir yüklenme göstergesi göster.

Aynı anda birden fazla giriş isteğinin gönderilmesini engelle.

Form geçersizse backend'e istek gönderme.

## 13. Destek ve iletişim alanı

Giriş Yap butonunun altında referans tasarıma uygun şekilde destek alanı oluştur.

Küçük çizgisel destek veya kulaklık ikonu kullan.

Metin:

Giriş yapmakta sorun mu yaşıyorsunuz?

Alt bağlantı:

Yöneticinizle iletişime geçin

Bağlantı turkuaz renkli olmalıdır.

Gerçek destek telefon numarası veya e-posta adresi tanımlanmamışsa sahte iletişim bilgisi oluşturma.

Bağlantıya basıldığında kullanıcının kendi şirket yöneticisiyle iletişime geçmesi gerektiğini açıklayan sade bir dialog göster.

## 14. Kurumsal alt bilgi

Ekranın alt bölümünde aşağıdaki metinleri göster:

ELEVORA CRM

Asansör Yönetim ve Bakım Sistemi

© 2026 ELEVORA

Metinler ortalanmış, küçük boyutlu ve ikincil metin renginde olmalıdır.

Alt bilgi, büyük ekranlarda ekranın alt bölümünde konumlanmalı; küçük ekranlarda veya klavye açıldığında kaydırılabilir içerikle birlikte hareket edebilmelidir.

## 15. Tipografi ve ortak tasarım sistemi

Inter yazı tipi veya mevcut projede tanımlanmış, Türkçe karakterleri destekleyen benzer bir sans-serif yazı tipi kullan.

| Bileşen | Boyut | Kalınlık |
|---|---:|---|
| Karşılama başlığı | 28 | Bold |
| Ürün adı | 16 | Medium |
| Açıklama | 14 | Regular |
| Form alanı başlığı | 14 | Medium |
| Form alanı metni | 15–16 | Regular |
| Buton metni | 16 | SemiBold |
| Alt bilgi | 11–12 | Regular |

Mevcut `core/theme/` ve `core/constants/` dizinlerini kullan.

Ortak renk, tipografi, giriş alanı, buton ve boşluk standartlarını merkezi şekilde tanımla.

Bu standartlar gelecekte geliştirilecek ELEVORA Mobile ekranlarında tekrar kullanılabilir olmalıdır.

Gereksiz tema varyasyonları veya karanlık tema geliştirme.

## 16. Flutter katmanlı mimarisi

PDD-001 kapsamında oluşturulan dizin yapısını koru.

Mevcut dosya yapısına uygun olarak aşağıdaki sorumlulukları ayır:

- `core/config/`: Uygulama yapılandırması.
- `core/constants/`: Renkler ve ortak sabitler.
- `core/theme/`: Ortak Flutter teması.
- `core/network/`: HTTP istemcisi ve API iletişimi.
- `core/storage/`: Güvenli yerel veri saklama.
- `core/validators/`: Form validasyonları.
- `core/errors/`: Hata modelleri.
- `core/routes/`: Navigasyon altyapısı.
- `models/`: Authentication istek ve cevap modelleri.
- `services/`: Authentication API iletişimi.
- `repositories/`: Authentication veri erişim soyutlaması.
- `providers/`: Authentication durum yönetimi.
- `screens/`: Giriş ekranı.
- `widgets/`: Yeniden kullanılabilir görsel bileşenler.

Önerilen giriş ekranı dosyası:

`lib/screens/auth/login_screen.dart`

Ortak bileşenler için uygun ve anlamlı İngilizce dosya isimleri kullan.

Bütün kodu `main.dart` içerisinde yazma.

Widget, servis ve iş mantığı sorumluluklarını birbirinden ayır.

Mevcut state management kararı kesinleşmemişse ağır bir framework ekleme. Flutter'ın yerleşik ChangeNotifier gibi mekanizmalarıyla sade bir çözüm oluştur ve tercihini dokümante et.

## 17. Authentication backend entegrasyonu

PDD-005 kapsamında geliştirilen Mobile Backend ile iletişim kur.

Mevcut endpoint'ler:

- `POST /api/auth/login`
- `POST /api/auth/refresh`
- `POST /api/auth/logout`
- `GET /api/auth/me`

Mevcut API sözleşmesini ve backend DTO sınıflarını incele.

Login isteğinde backend'in beklediği aşağıdaki alanları sözleşmeye uygun biçimde gönder:

- email
- password
- deviceId
- deviceName
- platform

Cihaz kimliği için cihazın donanımsal veya kişisel kimlik bilgilerini kullanma. Uygulama kurulumuna özgü, güvenli şekilde üretilen ve saklanan bir kimlik kullan.

Backend adresini merkezi yapılandırma üzerinden yönet.

Android emülatörü için geliştirme adresi:

`http://10.0.2.2:8082`

Bu adresi widget içerisine sabit olarak yazma.

Gerçek cihaz ve canlı ortam için farklı backend adreslerinin yapılandırılabilmesini sağla.

Canlı ortamda HTTPS kullanılması gerekmektedir.

Geliştirme ortamında HTTP erişimi gerekiyorsa yalnızca debug yapılandırmasına özel, sınırlı bir çözüm kullan.

CRM Backend'e Flutter üzerinden doğrudan kimlik doğrulama isteği gönderme.

Flutter yalnızca Mobile Backend ile iletişim kuracaktır.

## 18. Rol bazlı authentication durumu

Mobil uygulamada iki rol bulunmaktadır:

- COMPANY_ADMIN
- FIELD_PERSONNEL

Her iki kullanıcı aynı giriş ekranını kullanacaktır.

Giriş ekranında rol seçimi, şirket seçimi veya Super Admin giriş seçeneği oluşturma.

Kullanıcı rolünü backend cevabından al.

Başarılı giriş sonrasında doğrulanmış authentication durumunu ve kullanıcı rolünü merkezi olarak yönet.

Gelecekte COMPANY_ADMIN ve FIELD_PERSONNEL rollerinin farklı ana sayfalara yönlendirilebilmesi için navigasyon altyapısını hazırla.

Ancak bu aşamada dashboard veya başka bir ekran geliştirme.

Başarılı girişten sonra kullanılacak navigasyon hedefi için test edilebilir bir callback veya merkezi yönlendirme sözleşmesi oluştur. Sahte dashboard ekranı üretme.

Backend tarafından desteklenmeyen bir rol döndürülürse kullanıcıya güvenli erişim hatası göster ve oturum bilgilerini temizle.

## 19. Token ve oturum güvenliği

Backend tarafından döndürülen access token ve refresh token değerlerini güvenli şekilde yönet.

- Token'ları düz metin dosyalarında saklama.
- Token'ları SharedPreferences içerisinde saklama.
- Parolayı cihazda saklama.
- Güvenli platform depolaması kullan.
- Token'ları debug çıktılarında gösterme.
- API isteklerinde Bearer token kullanımını destekle.
- Refresh token rotasyonunu mevcut backend sözleşmesine uygun yönet.
- Eşzamanlı token yenileme isteklerini kontrol et.
- Başarısız token yenileme sonrasında oturum bilgilerini temizle.
- Logout sırasında backend oturum sonlandırma işlemini destekle.
- Uygulama yeniden açıldığında mevcut oturumu doğrulamadan kullanıcıyı giriş yapmış kabul etme.

Gerekli Flutter paketlerini mevcut Flutter ve Dart sürümleriyle uyumluluğunu kontrol ederek ekle.

Eklenen bağımlılıkları ve kullanım gerekçelerini raporla.

## 20. Hata ve yüklenme durumları

Giriş ekranında aşağıdaki durumları yönet:

| Durum | Kullanıcı mesajı |
|---|---|
| Geçersiz giriş bilgileri | E-posta adresiniz veya şifreniz hatalı. |
| Yetkisiz hesap | Bu uygulamaya erişim yetkiniz bulunmamaktadır. |
| Bağlantı hatası | İnternet bağlantınızı kontrol ediniz. |
| İstek zaman aşımı | Bağlantı zaman aşımına uğradı. Lütfen tekrar deneyiniz. |
| HTTP 429 | Çok fazla giriş denemesi yaptınız. Lütfen daha sonra tekrar deneyiniz. |
| HTTP 503 | Giriş hizmeti şu anda kullanılamıyor. Lütfen daha sonra tekrar deneyiniz. |
| Beklenmeyen hata | Beklenmeyen bir hata oluştu. Lütfen tekrar deneyiniz. |

Backend hata sözleşmesine göre gerekli eşlemeleri yap.

Hataları Türkçe, anlaşılır ve kurumsal tasarımla uyumlu biçimde göster.

Ham JSON cevaplarını, stack trace bilgilerini veya dahili servis detaylarını kullanıcıya gösterme.

Başarısız giriş sonrasında form kullanılabilir durumda kalmalıdır.

Asenkron işlemler sırasında widget dispose edildiyse geçersiz context veya setState kullanma.

TextEditingController ve gerekli diğer kaynakları dispose et.

## 21. Responsive tasarım ve erişilebilirlik

Aşağıdaki Flutter bileşenlerinden uygun olanları kullan:

- Scaffold
- SafeArea
- LayoutBuilder
- SingleChildScrollView
- ConstrainedBox
- Column
- Row
- Padding
- Image.asset
- Form
- TextFormField
- Checkbox
- IconButton
- ElevatedButton
- TextButton

Sabit ekran yüksekliğine bağımlı yerleşim oluşturma.

Klavye açıldığında RenderFlex overflow oluşmamalıdır.

Giriş alanları ve Giriş Yap butonu kaydırılarak erişilebilir kalmalıdır.

Aşağıdaki mantıksal ekran boyutlarında yerleşimi kontrol et:

- 320 × 568
- 360 × 800
- 390 × 844
- 412 × 915

Büyük yazı ölçeğinde metinlerin kesilmemesine dikkat et.

Dokunmatik bileşenler için yeterli etkileşim alanı sağla.

Şifre görünürlüğü ikonuna erişilebilirlik etiketi ekle.

## 22. Gerçek CRM entegrasyonunun mevcut durumu

PDD-005 kapsamında Mobile Backend authentication altyapısı geliştirilmiştir.

Ancak CRM tarafındaki gerçek mobil kimlik doğrulama ve erişim kontrol endpoint'leri henüz tamamlanmamıştır.

Bu nedenle gerçek CRM hesabıyla giriş işlemi şu anda HTTP 503 veya ilgili servis hatasıyla sonuçlanabilir.

Bu durumu gizlemek için:

- Sabit kullanıcı oluşturma.
- Sahte başarılı giriş cevabı üretme.
- Backend doğrulamasını atlama.
- Belirli e-posta ve parola değerlerini otomatik kabul etme.
- Kullanıcıyı doğrulama yapılmadan giriş yapmış kabul etme.

Testlerde mock authentication repository veya kontrollü HTTP cevapları kullanılabilir.

Ancak mock davranışlar normal uygulama çalışma ortamında bulunmamalıdır.

Gerçek CRM entegrasyonu tamamlanmadığı sürece uçtan uca giriş işlemini tamamlanmış olarak raporlama.

## 23. Test gereksinimleri

Flutter test altyapısını kullanarak aşağıdaki senaryoları doğrula:

1. Giriş ekranının başarılı şekilde oluşturulması.
2. Kurumsal başlık ve metinlerin görüntülenmesi.
3. E-posta ve şifre alanlarının bulunması.
4. Boş form gönderiminin engellenmesi.
5. Geçersiz e-posta biçiminin reddedilmesi.
6. Şifrenin varsayılan olarak gizlenmesi.
7. Göz ikonuyla şifre görünürlüğünün değişmesi.
8. Beni Hatırla seçeneğinin çalışması.
9. Şifremi Unuttum bağlantısının doğru davranması.
10. Destek bağlantısının doğru davranması.
11. Giriş sırasında yüklenme durumunun gösterilmesi.
12. Tekrarlanan giriş isteklerinin engellenmesi.
13. COMPANY_ADMIN başarılı mock giriş cevabının işlenmesi.
14. FIELD_PERSONNEL başarılı mock giriş cevabının işlenmesi.
15. Geçersiz kullanıcı rolünün reddedilmesi.
16. HTTP 401 hata durumunun gösterilmesi.
17. HTTP 403 hata durumunun gösterilmesi.
18. HTTP 503 hata durumunun gösterilmesi.
19. Ağ bağlantısı ve zaman aşımı hatalarının yönetilmesi.
20. Küçük ekranlarda overflow oluşmaması.
21. Klavye açıldığında formun erişilebilir kalması.
22. Token ve parola saklama güvenliği.
23. Refresh token rotasyonu ve başarısız oturum yenileme davranışı.

Widget testleri, unit testler ve gerçek cihaz/emülatör doğrulamalarını birbirinden ayrı raporla.

Aşağıdaki komutları çalıştır:

- `flutter pub get`
- `dart format`
- `flutter analyze`
- `flutter test`

Dart format işlemini yalnızca oluşturulan veya değiştirilen Dart dosyalarına uygula.

Uygun Android emülatörü veya cihaz mevcutsa uygulamayı başlat ve referans görselle karşılaştır.

Gerçek cihaz veya emülatör mevcut değilse görsel doğrulamanın tamamlanamadığını açıkça belirt.

## 24. PDD dokümantasyonu

Aşağıdaki geliştirme dokümanlarını oluştur:

- `docs/modules/authentication/08-login-frontend-requirements.md`
- `docs/modules/authentication/09-login-frontend-architecture.md`
- `docs/modules/authentication/10-login-frontend-test-results.md`
- `prompts/Security/006-login-frontend.md`

PDD-006 geliştirme promptunun tamamını hiçbir değişiklik yapmadan `006-login-frontend.md` dosyasına arşivle.

Ana README, gereksinim izlenebilirliği ve prompt indeksini güncelle.

Önceki PDD promptlarının orijinal metinlerini değiştirme.

Proje sahibi tarafından sağlanan Stitch tasarım promptunu, Word belgesini veya referans ekran görüntüsünü bu aşamada proje dokümantasyonuna ekleme.

Bu tasarım belgeleri proje sahibi tarafından daha sonra toplu şekilde eklenecektir.

Uygulamanın çalışması için gerekli orijinal logo asset'i bu kısıtlamanın dışındadır.

Yalnızca mevcut PDD-006 geliştirme promptunu arşivle.

## 25. Kapsam dışı işlemler

Bu aşamada aşağıdaki işlemleri gerçekleştirme:

- Ana sayfa veya dashboard geliştirme.
- Açılış ekranı geliştirme.
- Onboarding ekranları oluşturma.
- Kayıt ekranı oluşturma.
- Şifre sıfırlama ekranı oluşturma.
- Alt navigasyon menüsü geliştirme.
- Görev, bakım veya arıza ekranları oluşturma.
- Super Admin mobil ekranı oluşturma.
- Sosyal medya ile giriş ekleme.
- Google veya Apple ile giriş ekleme.
- Yeni şirket oluşturma özelliği ekleme.
- Spring Boot backend kaynak kodunu değiştirme.
- CRM kaynak kodunu değiştirme.
- PostgreSQL şemasını değiştirme.
- Flyway migration ekleme.
- Sahte kullanıcı veya sahte giriş mekanizması oluşturma.
- Önceki PDD arşivlerini değiştirme.
- Git commit veya push gerçekleştirme.

Kurumsal kullanıcı kayıt ve davet mekanizması ayrı bir PDD aşamasında ele alınacaktır.

## 26. Kabul kriterleri

- Giriş ekranı referans görsele yüksek düzeyde sadık olmalıdır.
- Kurumsal renk paleti korunmalıdır.
- Orijinal logo doğru kullanılmalıdır.
- Bütün kullanıcı metinleri Türkçe olmalıdır.
- Form alanları etkileşimli ve doğrulanabilir olmalıdır.
- Şifre gösterme ve gizleme çalışmalıdır.
- Beni Hatırla seçeneği güvenli şekilde çalışmalıdır.
- Giriş isteği sırasında yüklenme durumu gösterilmelidir.
- Mevcut authentication backend sözleşmesi kullanılmalıdır.
- İki kullanıcı rolü desteklenmelidir.
- Token yönetimi güvenli olmalıdır.
- Küçük ekranlarda ve klavye açıldığında taşma oluşmamalıdır.
- Katmanlı mimari korunmalıdır.
- Flutter analyze ve test sonuçları raporlanmalıdır.
- PDD-006 prompt arşivi hazırlanmalıdır.
- Backend ve CRM kaynak kodları değiştirilmemelidir.

## 27. Sonuç raporu

Geliştirme tamamlandığında Türkçe bir sonuç raporu hazırla.

Raporda aşağıdaki bilgiler bulunmalıdır:

- Oluşturulan ve güncellenen dosyalar.
- Giriş ekranının referans tasarıma uygunluğu.
- Logo kullanım durumu.
- Ortak tema ve tasarım altyapısı.
- Form validasyonları.
- Authentication API entegrasyonu.
- Rol bazlı kullanıcı durumu.
- Güvenli token yönetimi.
- Eklenen Flutter bağımlılıkları ve gerekçeleri.
- Unit ve widget test sonuçları.
- Flutter analyze sonucu.
- Android emülatör veya gerçek cihaz doğrulaması.
- Gerçek CRM giriş entegrasyonunun mevcut durumu.
- Açık kalan gereksinimler.
- PDD dokümantasyonu ve prompt arşivi.
- PDD-006 tamamlanma durumu.

Başarıyla doğrulanmamış hiçbir işlemi tamamlanmış olarak gösterme.