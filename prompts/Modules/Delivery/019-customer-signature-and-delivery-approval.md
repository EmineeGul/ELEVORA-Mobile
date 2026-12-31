# PDD-019 – Müşteri İmzası ve Teslim Onayı Modülü

## 1. Proje bağlamı

ELEVORA Mobile – Asansör Bakım ve Teknik Servis Yönetimi projesinin Müşteri İmzası ve Teslim Onayı modülünü geliştir.

- Proje dizini: `C:\Mobil\ELEVORA Mobile`
- Frontend: Flutter ve Dart
- Backend: Java 17 ve Spring Boot
- Veritabanı: PostgreSQL 17
- Migration yönetimi: Flyway
- Mimari: Mevcut katmanlı mimari
- Geliştirme yaklaşımı: Prompt Driven Development (PDD)

Paylaştığım ekran görselini tasarım referansı olarak kullan. Görseldeki örnek verileri sabit kodlama. Bütün işlevleri gerçek backend ve veritabanı kayıtlarıyla ilişkilendir.

## 2. Zorunlu PDD prompt arşivleme

Herhangi bir geliştirmeye başlamadan önce bu promptun tamamını, hiçbir cümlesini değiştirmeden aşağıdaki dosyaya kaydet:

`prompts/Modules/Delivery/019-customer-signature-and-delivery-approval.md`

- Prompt indeksini güncelle.
- Kaynak prompt ile arşivlenen dosyanın SHA-256 değerlerini karşılaştır.
- Önceki PDD promptlarını değiştirme.
- Teknik karar onaylarını PDD-019-A olarak ayrı dosyada sakla.
- Sonraki revizyonları PDD-019-R01, R02 şeklinde ayrı dosyalarda sakla.
- Stitch tasarım promptunu oluşturma, tahmin etme veya arşivleme. Kullanıcı daha sonra sağlayacaktır.
- Paylaşılan görselin tasarım referansı olarak kullanıldığını belgele.

## 3. Mevcut sistemin incelenmesi

Geliştirmeden önce aşağıdaki modülleri ve ilişkilerini incele:

- PDD-010: Görev Detayı
- PDD-011: Bakım İşlemi
- PDD-012: Arıza ve Servis İşlemi
- PDD-013: Fotoğraf ve Belge Yönetimi
- PDD-014: Malzeme ve Parça Yönetimi
- PDD-015: Modül geliştirmeleri ve doğrulama
- PDD-016: Türkçe karakter desteği
- PDD-017: Görev tamamlama, sayaç ve yönetici onay akışı
- PDD-017-R01: Görevi Bitir işlemi
- PDD-018: İşlem Özeti ve Servis Raporu

Mevcut servis raporu, görev yaşam döngüsü, müşteri imzası tablosu, onay kayıtları ve dosya depolama altyapısını incele.

PDD-018 kapsamında oluşturulan V9 migration'ın yerel geliştirme veritabanına uygulanıp uygulanmadığını doğrula. Uygulanmamışsa kullanıcı onayı olmadan yerel veritabanına uygulama.

## 4. Modülün amacı

Saha personelinin gerçekleştirdiği bakım, arıza veya servis işlemlerine ilişkin raporu müşteriye sunmasını, teslim bilgilerini kaydetmesini, dijital imza almasını ve görevi yönetici onayına göndermesini sağla.

Bakım, arıza ve servis görevleri için üç ayrı ekran oluşturma. Görev türüne göre dinamik çalışan ortak bir ekran geliştir.

Müşteri imzası, yönetici onayı veya resmi asansör uygunluk belgesi yerine geçmemelidir.

## 5. Tasarım bütünlüğü

Paylaşılan ekran görselini temel alarak mevcut kurumsal tasarımı koru.

- Ana renk: #102D4F
- İkincil renk: #008F91
- Arka plan: #F5F7FA
- Kart yüzeyleri: #FFFFFF
- Mevcut tipografi ve ikonlar
- Yuvarlatılmış kart köşeleri
- Sabit AppBar
- Sabit alt işlem alanı
- Beş sekmeli mevcut alt navigasyon

Alt navigasyon sıralaması değişmeyecektir:

1. Ana Sayfa
2. Görevler
3. Takvim
4. Müşteriler
5. Ayarlar

Görevler sekmesi aktif olmalıdır.

Ekran farklı Android ekran boyutlarında taşma oluşturmamalıdır. Ana içerik kaydırılabilir olmalıdır.

## 6. Üst uygulama çubuğu

- Geri dönüş oku
- Müşteri İmzası başlığı
- Mevcut bildirim ikonu

Geri dönüş işlemi kullanıcıyı İşlem Özeti ve Servis Raporu ekranına yönlendirmelidir.

Kaydedilmemiş değişiklikler varsa mevcut güvenli çıkış yaklaşımını kullan.

## 7. Görev tamamlama aşamaları

Mevcut dört aşamalı ilerleme göstergesini kullan:

1. İşlem
2. Rapor
3. İmza
4. Onay

Aşamaların durumları backend verilerinden türetilmelidir.

Müşteri imzası alınmış olsa bile yönetici onayı gerçekleşmeden Onay aşaması tamamlanmış gösterilmemelidir.

## 8. Görev özet kartı

Gerçek görev kaydından aşağıdaki bilgileri getir:

- Görev numarası
- Görev türü
- Müşteri
- Bina
- Asansör
- Atanmış personel
- Görev tarihi
- Görev durumu

Mevcut sistemde bulunmayan müşteri veya asansör bilgilerini uydurma. Mevcut kimlikleri veya uygun boş durum açıklamalarını kullan.

## 9. Servis raporu teslim özeti

PDD-018 kapsamında geliştirilen gerçek servis raporuyla bağlantı kur.

Gösterilecek bilgiler:

- Rapor numarası
- Rapor türü
- Rapor sürümü
- Hazırlayan personel
- Çalışma süresi
- Rapor doğrulama durumu
- Teknik değerlendirme
- Kritik güvenlik uyarıları

İki işlem sun:

- Raporu Görüntüle
- Raporu Düzenle

Raporu Düzenle işlemi mevcut yetkilendirme kurallarına tabi olmalıdır.

İmzaya hazır olmayan raporlar için imza kaydetme ve nihai gönderim engellenmelidir.

## 10. Teknik durum özeti

Servis raporundaki gerçek teknik değerlendirmeyi salt okunur göster.

Mevcut bakım, arıza ve servis güvenlik kurallarını değiştirme.

Müşteri imzası alınması:

- Kritik güvenlik uyarılarını kaldırmamalıdır.
- Başarısız kontrolleri başarılı hale getirmemelidir.
- Asansörün teknik durumunu değiştirmemelidir.
- Kullanım dışı önerisini geçersiz kılmamalıdır.

## 11. Teslim alan kişi bilgileri

Aşağıdaki alanları oluştur:

- Ad soyad
- Görevi veya yetkisi
- Telefon numarası – isteğe bağlı
- Diğer yetki açıklaması – gerektiğinde

Yetki seçenekleri:

- Bina Yöneticisi
- Site Yöneticisi
- Apartman Görevlisi
- Firma Yetkilisi
- Müşteri Temsilcisi
- Yetkili Diğer Kişi

İmza alınması durumunda ad soyad ve yetki zorunlu olmalıdır.

Diğer seçildiğinde açıklama zorunlu olmalıdır.

T.C. kimlik numarası, kimlik fotoğrafı veya gereksiz kişisel veri isteme.

Kayıtlı müşteri yetkilisi seçimini yalnızca mevcut gerçek veri altyapısı destekliyorsa etkinleştir. Sahte müşteri kayıtları oluşturma.

## 12. Teslim ve imza durumları

İki temel seçenek sun:

- Müşteri imzası alınacak.
- Müşteri imzası alınamadı.

Seçime göre ilgili form alanlarını dinamik olarak göster.

İmza alınamaması müşteri tarafından onay verilmiş gibi kaydedilmemelidir.

İmzalı ve imzasız teslim durumları backend tarafında açık biçimde ayrıştırılmalıdır.

## 13. Müşteri teslim beyanı

Aşağıdaki beyanı göster:

“Gerçekleştirilen bakım veya servis işlemleri hakkında bilgilendirildim. Servis raporunu inceleme fırsatı buldum ve raporun tarafıma sunulduğunu kabul ediyorum.”

Altında varsayılan olarak işaretlenmemiş bir onay kutusu bulunmalıdır.

Onay kutusu metni:

“Yukarıdaki teslim beyanını okudum ve onaylıyorum.”

Beyanın sürümü ve imza sırasında gösterilen metni ilgili teslim kaydıyla ilişkilendir.

Müşterinin bütün haklarından vazgeçtiğini veya asansörün güvenliğini garanti ettiğini belirten ifadeler kullanma.

Teslim beyanı ile kişisel verilerin işlenmesine ilişkin bilgilendirmeyi birbirinden ayır.

## 14. Dijital imza bileşeni

Telefon ekranında parmakla çizim yapılabilen gerçek bir dijital imza alanı geliştir.

- Yaklaşık 200–240 mantıksal piksel yükseklik
- Kullanılabilir genişliğin tamamı
- Beyaz arka plan
- Koyu lacivert imza çizgisi
- Yuvarlatılmış kenarlık
- Boş imza alanı açıklaması
- İmza çizilirken dikey kaydırmanın geçici engellenmesi

Mevcut Flutter sürümüyle uyumlu bir imza paketi veya CustomPainter tabanlı çözüm değerlendir.

Yeni bağımlılık eklemeden önce teknik gerekçesini ve uyumluluğunu bildir.

İmza alanı yalnızca dekoratif bir görsel olmamalıdır.

## 15. İmza işlemleri

Aşağıdaki işlevleri gerçekleştir:

- İmza çizme
- İmzayı temizleme
- Yeniden imza alma
- İmzayı kaydetme
- Kaydedilmiş imzayı yetkili olarak görüntüleme

Boş veya geçersiz çizimler kaydedilememelidir.

Müşteri teslim beyanı onaylanmadan imza kaydedilememelidir.

Kaydetme işlemi backend tarafından başarıyla tamamlanmadan başarı mesajı gösterme.

Kaydedilmiş imzanın değiştirilmesi durumunda yeniden müşteri doğrulaması gerektir.

İmza görseli müşteri adına teknisyen tarafından oluşturulmamalıdır. Önceki imzaların kopyalanması, galeriden imza yüklenmesi veya başka görevlerde yeniden kullanılması için işlev ekleme.

Uygulamanın çizimi yapan kişinin kimliğini teknik olarak kesin biçimde doğrulayamayacağını dokümantasyonda belirt.

## 16. İmza güvenliği ve depolama

PDD-013 kapsamında geliştirilen özel dosya depolama altyapısını incele ve uygun olduğu ölçüde yeniden kullan.

İmzalar genel saha fotoğrafı galerisine dahil edilmemelidir.

Aşağıdaki güvenlik özelliklerini sağla:

- Yetkisiz erişime kapalı depolama
- Tahmin edilemeyen dosya referansları
- SHA-256 bütünlük doğrulaması
- Dosya biçimi ve içerik doğrulaması
- Dosya boyutu ve görüntü boyutu sınırları
- Organizasyon izolasyonu
- Görev ve rapor ilişkisi
- Yetkili API üzerinden görüntüleme
- Dosya yolu manipülasyonuna karşı koruma

İmza görsellerini, kişisel verileri veya gerçek müşteri bilgilerini GitHub'a yükleme.

İmza dosyalarının saklama ve silme politikasını genel saha fotoğraflarının 30 günlük silme kuralına otomatik olarak bağlama. Ayrı teknik karar olarak kullanıcı onayına sun.

## 17. Rapor sürümü ve imza bütünlüğü

Her imza kaydını imzalanan servis raporunun belirli sürümüyle ilişkilendir.

Mevcut PDD-018 rapor sürümleme ve içerik bütünlüğü mekanizmasını kullan.

İmzalanan raporun müşteriye sunulan içeriğinde değişiklik meydana gelirse:

- Önceki imza geçmişte korunmalıdır.
- Önceki imza güncel rapor için geçerli sayılmamalıdır.
- Yeni rapor sürümü için yeniden imza alınmalıdır.
- Kullanıcıya açık uyarı gösterilmelidir.

İmza geçersizleştirme işlemi backend tarafından uygulanmalıdır.

İmza kaydetme ile eşzamanlı rapor değişikliği arasındaki yarış durumlarını engelle.

İmzalanan rapor içeriğini sonradan sessizce değiştirme.

## 18. İmza alınamaması

Aşağıdaki nedenleri destekle:

- Müşteri adreste bulunamadı.
- Bina yetkilisine ulaşılamadı.
- Müşteri imza vermeyi reddetti.
- Teknik nedenlerle imza alınamadı.
- Diğer.

Gerekçe seçimi ve açıklama zorunlu olmalıdır.

Mevcut fotoğraf veya belge kayıtlarıyla teslim girişimi arasında isteğe bağlı bağlantı kurulabilmesini değerlendir.

İmzasız teslim kayıtlarında sahte imza, sahte teslim beyanı veya sahte müşteri onayı oluşturma.

İmzasız gönderim politikasını geliştirme öncesinde kullanıcı onayına sun.

## 19. Müşteri görüşleri

İsteğe bağlı çok satırlı müşteri açıklaması alanı oluştur.

Müşteri görüşlerini teknisyenin teknik açıklamalarından ayrı sakla.

Türkçe karakter desteğini koru.

PDD-016 kapsamında geliştirilen yerelleştirme ve Unicode davranışlarını bozma.

Memnuniyet anketi, satış değerlendirmesi veya reklam özelliği ekleme.

## 20. Teslim kayıt bilgileri

Aşağıdaki bilgileri gerçek kayıt üzerinden göster:

- Teslim alan kişi
- Yetkisi
- Teslim tarihi ve saati
- İmza kayıt tarihi ve saati
- İlgili görev numarası
- Servis raporu numarası
- Servis raporu sürümü
- İmza durumu

Güvenilir kayıt zamanları backend tarafından oluşturulmalıdır.

Henüz gerçekleşmemiş teslim veya imza işlemleri için tarih ve saat uydurma.

İmza alınamaması durumunda teslim girişimi ile başarılı teslimi birbirinden ayır.

## 21. Gönderim öncesi kontrol listesi

Aşağıdaki doğrulamaları göster:

- Teknik işlem kayıtları
- Zorunlu kontrol ve test kayıtları
- Servis raporu doğrulaması
- Teknisyen beyanı
- Teslim alan kişi bilgileri
- Müşteri teslim beyanı
- Geçerli müşteri imzası veya izin verilen imzasız gönderim gerekçesi

Kontrol sonuçları gerçek backend doğrulamalarından gelmelidir.

İmzasız gönderim seçildiğinde müşteri beyanını veya imzasını tamamlanmış gösterme. İlgili koşulları uygulanabilirlik durumuna göre değerlendir.

Frontend doğrulamalarını aşarak doğrudan API üzerinden geçersiz görev gönderilmesini engelle.

## 22. Görev tamamlama akışına entegrasyon

PDD-017 ve PDD-018 kapsamında geliştirilen mevcut akışı koruyarak müşteri imzası aşamasını entegre et.

Hedef akış:

Görev Detayı → Teknik İşlem → İşlem Özeti ve Servis Raporu → Müşteri İmzası ve Teslim Onayı → Yönetici Değerlendirmesi → Tamamlandı

Mevcut Görevi Bitir düğmesini kaldırma.

Görevi Bitir işlemi kullanıcıyı eksik teknik kayıt, rapor veya teslim aşamasına uygun şekilde yönlendirmelidir.

Yeni imza gereksinimleri etkinleştirildiğinde eski gönderim yollarının bu gereksinimleri atlamasına izin verme.

Daha önce gönderilmiş veya tamamlanmış görevleri geriye dönük olarak geçersiz hale getirme.

Mevcut ve yeni görevlerin geçiş politikasını kullanıcı onayına sun.

## 23. Sayaç yönetimi

PDD-017 kapsamında geliştirilen sunucu temelli sayaç yönetimini koru.

- İmza ekranına geçiş yeni sayaç oluşturmamalıdır.
- İmza kaydetmek görevi tamamlamamalıdır.
- Taslak kaydetmek sayacı sıfırlamamalıdır.
- Mevcut ara verme ve devam etme kuralları korunmalıdır.
- Başarılı nihai gönderim sonrasında sayaç durmalıdır.
- Başarısız gönderim sonrasında görev ve sayaç durumu hatalı değiştirilmemelidir.
- Önceki çalışma süreleri korunmalıdır.

Sayaç için ikinci bir bağımsız süre hesaplama sistemi oluşturma.

## 24. Yönetici onayına gönderme

Mevcut görev gönderim API'sini uygun biçimde genişlet veya yeniden kullan.

Gönderim sırasında aşağıdaki işlemler atomik biçimde gerçekleştirilmelidir:

- Teknik kayıtların doğrulanması
- Rapor sürümünün doğrulanması
- İmza veya geçerli imzasız gönderim gerekçesinin doğrulanması
- Değişmez gönderim içeriğinin oluşturulması
- Sayacın durdurulması
- Görev durumunun değiştirilmesi
- Yönetici onay kaydının oluşturulması
- Mevcut bildirim kayıtlarının oluşturulması

Herhangi bir adım başarısız olursa transaction geri alınmalıdır.

Tekrarlanan dokunmalar ve eşzamanlı istekler mükerrer onay veya bildirim kayıtları oluşturmamalıdır.

Başarılı gönderim sonrasında görev Yönetici Onayı Bekleniyor durumuna geçmelidir.

## 25. Revizyon süreci

Mevcut yönetici revizyon kurallarını koru.

Revizyon istendiğinde:

- Önceki gönderim ve imza geçmişi korunmalıdır.
- Önceki imzalanmış rapor içeriği değiştirilememelidir.
- Yeni rapor sürümü oluşturulduğunda güncel imza geçerliliği kontrol edilmelidir.
- Gerekli durumda yeniden müşteri imzası alınmalıdır.
- Önceki çalışma süreleri korunmalıdır.

Onaylanmış görevler yetkisiz olarak düzenlenememelidir.

## 26. Yetkilendirme

Mevcut rol ve organizasyon izolasyonunu koru.

FIELD_PERSONNEL:

- Kendisine atanmış ve düzenlenebilir görevlerde teslim ve imza işlemlerini gerçekleştirebilir.

COMPANY_ADMIN:

- PDD-011 ve PDD-012-B kapsamında mevcut görev türü ve atama yetkileri korunmalıdır.
- Yeni bakım düzenleme yetkisi otomatik olarak eklenmemelidir.
- Başka personelin imzasını değiştirememelidir.
- Mevcut öz onay engeli korunmalıdır.

Başka organizasyona ait görev, rapor, imza ve teslim bilgilerine erişim engellenmelidir.

Yetkilendirme yalnızca Flutter arayüzüne bırakılmamalıdır.

## 27. Veritabanı tasarımı

Mevcut `musteri_imzalari` tablosunu ve ilişkili tabloları ayrıntılı incele.

Aynı işlevi gerçekleştiren gereksiz yeni tablolar oluşturma.

Aşağıdaki bilgilerin mevcut şemada nasıl saklanacağını değerlendir:

- Organizasyon
- Görev
- Servis raporu ve sürümü
- Rapor içerik özeti
- Teslim alan kişi
- Yetki
- İsteğe bağlı telefon
- Teslim beyanı ve sürümü
- İmza durumu
- İmza dosya referansı
- İmza SHA-256 değeri
- İmza alınamama gerekçesi
- Müşteri açıklaması
- Sunucu kayıt zamanları
- Kaydı oluşturan kullanıcı
- Kayıt sürümü
- Geçersizleştirme nedeni
- İşlem geçmişi

Gerekli foreign key, unique, check constraint ve indeksleri tasarla.

Organizasyonlar arası hatalı ilişki kurulmasını veritabanı ve servis katmanında engelle.

## 28. Flyway migration

Mevcut son migration sürümünü doğrula.

V9 son migration ise gerekli değişiklikler için V10 oluşturmayı değerlendir.

- Önceki migration dosyalarını değiştirme.
- Mevcut kayıtları silme.
- Veritabanını sıfırlama.
- Sahte müşteri imzaları üretme.
- Migration'ı önce izole test veritabanında doğrula.
- Yerel geliştirme veritabanına uygulamadan önce kullanıcı onayı al.

## 29. Backend API tasarımı

Mevcut API isimlendirme standartlarına uygun endpointler oluştur.

Aşağıdaki işlemleri destekle:

- Teslim ve imza kaydını getirme
- Teslim taslağı oluşturma veya güncelleme
- İmza kaydetme
- Yetkili imza görüntüleme
- İmza alınamama kaydı oluşturma
- İmza geçerliliğini doğrulama
- Gönderim hazırlığını doğrulama

Mevcut görev gönderim endpointini gereksiz yere çoğaltma.

Endpoint isimlerini mevcut mimariyi inceledikten sonra kesinleştir.

DTO, controller, service, repository, validation ve exception katmanlarını mevcut proje standartlarına uygun oluştur.

## 30. Flutter mimarisi

Mevcut klasör ve katman yapısını koru.

Gerekli bileşenleri oluştur:

- Teslim ve imza ekranı
- Veri modelleri
- Repository
- Provider veya mevcut durum yönetimi
- API bağlantıları
- Dijital imza widget'ı
- Teslim alan kişi formu
- Rapor özet kartı
- İmza durumu bileşeni
- Gönderim kontrol listesi

Mevcut ortak widget'ları uygun olduğu ölçüde yeniden kullan.

Gereksiz mimari değişiklik yapma.

## 31. Sabit alt işlem alanı

İki temel işlem bulunmalıdır:

- Taslak Kaydet
- Yönetici Onayına Gönder

Taslak Kaydet işlemi görevi onaya göndermemelidir.

Yönetici Onayına Gönder düğmesi gerekli koşullar sağlanmadığında pasif olmalıdır.

Gönderim öncesinde kullanıcıdan açık doğrulama al.

Gönderim sırasında yükleniyor durumu göster ve tekrarlanan dokunmaları engelle.

## 32. Hata ve durum yönetimi

Aşağıdaki durumları destekle:

- Yükleniyor
- Bağlantı hatası
- Rapor bulunamadı
- Rapor imzaya hazır değil
- Boş imza
- Eksik teslim bilgileri
- Geçersiz imza
- Rapor sürümü değişti
- Kaydedilmemiş değişiklikler
- Eşzamanlı güncelleme
- Yetkisiz erişim
- Başarısız gönderim
- Başarılı gönderim
- Yönetici onayı bekleniyor

Başarısız işlemlerde kullanıcının mevcut form bilgilerini mümkün olduğunca koru.

İmza gibi hassas içerikleri korumasız yerel önbelleğe veya loglara yazma.

## 33. Kişisel verilerin korunması

İmza ve teslim bilgilerinin kişisel veri olduğunu dikkate al.

- Gereksiz kişisel veri toplama.
- İmza görsellerini genel galeride gösterme.
- İmza içeriklerini uygulama loglarına yazma.
- Kişisel verileri test raporlarına ekleme.
- Yetkisiz indirme ve görüntülemeyi engelle.
- Gerçek müşteri bilgilerini test verisi olarak kullanma.

Kişisel verilerin işlenmesine ilişkin bilgilendirme alanını oluştur.

Kurum tarafından onaylanmış hukuki metin bulunmuyorsa bunu açıkça belirt. Hukuki uygunluğun kesin olarak sağlandığını iddia etme.

Bu modülü nitelikli elektronik imza veya resmi güvenlik sertifikası sistemi olarak tanımlama.

## 34. Backend testleri

En az aşağıdaki senaryoları doğrula:

1. Geçerli teslim taslağı oluşturma.
2. Taslağı güncelleme.
3. Geçerli imza kaydetme.
4. Boş imzanın reddedilmesi.
5. Geçersiz dosya biçiminin reddedilmesi.
6. Dosya boyutu sınırı.
7. Teslim alan kişi bilgisi eksikliği.
8. Teslim beyanı eksikliği.
9. Geçersiz rapor sürümü.
10. Rapor değişikliğinde imza geçersizliği.
11. İmza geçmişinin korunması.
12. İmza alınamama gerekçesi.
13. Geçersiz imzasız gönderimin engellenmesi.
14. Başka görevin imzasının kullanılamaması.
15. Başka organizasyona erişim engeli.
16. Başka personele atanmış görevde değişiklik engeli.
17. Onay bekleyen görevde düzenleme engeli.
18. Tamamlanmış görevde düzenleme engeli.
19. Eşzamanlı rapor ve imza güncellemesi.
20. Mükerrer gönderim koruması.
21. Başarılı gönderimde sayacın durması.
22. Başarısız gönderimde transaction geri alma.
23. Revizyon sonrasında yeniden imza gereksinimi.
24. Mevcut yönetici öz onay engeli.
25. Önceki görevlerin geriye dönük bozulmaması.
26. Yetkisiz imza dosyası görüntüleme engeli.
27. Dosya bütünlüğü doğrulaması.
28. Türkçe karakterli teslim bilgilerinin korunması.

Testleri izole PostgreSQL ortamında gerçekleştir.

## 35. Flutter testleri

En az aşağıdaki senaryoları doğrula:

- Ekranın gerçek görev verileriyle açılması.
- Rapor bilgilerinin görüntülenmesi.
- İmza alanının çizim kabul etmesi.
- İmzayı temizleme.
- Boş imzada kaydetme engeli.
- Teslim beyanı onaylanmadan imza kaydetme engeli.
- İmza alınamama seçeneğinin formu değiştirmesi.
- Zorunlu gerekçe doğrulaması.
- Taslak kaydetme.
- Kaydedilmemiş değişiklik uyarısı.
- Rapor değişikliğinde yeniden imza uyarısı.
- Gönderim düğmesinin doğru etkinleşmesi.
- Başarısız gönderimde yanlış başarı mesajı gösterilmemesi.
- Başarılı gönderim sonrası doğru görev durumu.
- Küçük ekranlarda taşma kontrolü.
- Türkçe karakter desteği.
- Mevcut alt navigasyonun korunması.

## 36. Regresyon testleri

Önceki modüllerin işlevlerini bozmadığını doğrula.

Özellikle:

- Giriş ve oturum yönetimi
- Görev listesi
- Görev detayı
- Bakım işlemi
- Arıza ve servis işlemi
- Fotoğraf ve belge yönetimi
- Malzeme ve parça yönetimi
- Türkçe arama
- Sayaç yönetimi
- Görevi Bitir işlemi
- İşlem Özeti ve Servis Raporu
- Yönetici onay API'leri

Maven verify, Flutter test ve Flutter analyze çalıştır.

Gerçekte çalıştırılmamış testleri başarılı olarak raporlama.

## 37. Manuel kabul senaryoları

Mevcut yerel test görevlerini koru.

Gerekirse sentetik verilerle ayrı ve tekrarlanabilir PDD-019 test görevi oluşturulmasını değerlendir.

Manuel kabul belgesinde aşağıdaki senaryolar yer almalıdır:

- Servis raporundan imza ekranına geçiş
- Teslim alan kişi bilgilerinin girilmesi
- Parmakla imza çizilmesi
- İmzanın temizlenmesi
- İmzanın kaydedilmesi
- Taslağın yeniden açılması
- İmza alınamama akışı
- Rapor değişikliğinde yeniden imza
- Yönetici onayına gönderme
- Sayacın durması
- Uygulama yeniden açıldığında kayıtların korunması

Android emülatöründe otomatik işlem gerçekleştirme. Manuel kabul kullanıcı tarafından yapılacaktır.

## 38. PDD dokümantasyonu

`docs/modules/customer-signature-delivery/` dizininde aşağıdaki belgeleri oluştur:

1. `01-overview.md`
2. `02-requirements.md`
3. `03-architecture.md`
4. `04-business-rules.md`
5. `05-api-contract.md`
6. `06-database-mapping.md`
7. `07-signature-security-and-privacy.md`
8. `08-test-results.md`
9. `09-manual-acceptance.md`
10. `10-design-decisions.md`
11. `11-workflow-integration.md`

Ayrıca aşağıdaki mevcut belgeleri güncelle:

- README
- Prompt indeksi
- Gereksinim izlenebilirlik matrisi
- ER diyagramı
- Veri sözlüğü
- API dokümantasyonu
- Navigasyon mimarisi
- Flyway migration belgeleri

Her gereksinimin ilgili kod, API, veritabanı ve test karşılığını izlenebilir hale getir.

## 39. Kapsam dışında kalan işlemler

Bu aşamada aşağıdaki özellikleri geliştirme:

- Web CRM entegrasyonu
- Web yönetici ekranı
- Yeni yönetici onay ekranı
- Gerçek push bildirim altyapısı
- Resmi elektronik imza entegrasyonu
- Fatura ve ödeme işlemleri
- Yeni PDF üretim modülü
- Tam çevrimdışı senkronizasyon altyapısı
- Yeni ana navigasyon sekmeleri

Mevcut işlevler korunmalıdır.

## 40. Süreç ve çalışma ortamı kuralları

- CRM projesine müdahale etme.
- CRM veritabanına bağlanma.
- Mobil uygulamayı bağımsız geliştir.
- Android emülatörünü otomatik başlatma.
- Emülatörde otomatik giriş veya dokunma işlemleri yapma.
- Git commit veya push yapma.
- Mevcut kullanıcı verilerini silme.
- PostgreSQL ana servisini izinsiz durdurma.
- Başlangıçta ve bitişte 8082 portunu kontrol et.
- Yalnızca kendi başlattığın geçici süreçleri kapat.
- Test başarısız olsa bile geçici süreçleri temizle.
- Kullanıcıya ait çalışan süreçlere müdahale etme.

## 41. Geliştirme öncesi teknik karar onayı

Kodlamaya başlamadan önce mevcut sistemi incele ve aşağıdaki konularda teknik önerilerini sun:

1. Mevcut müşteri imzası tablosunun genişletilmesi.
2. V9 migration durumu ve olası V10 değişiklikleri.
3. Dijital imza için Flutter paketi veya CustomPainter seçimi.
4. İmza dosyalarının biçimi ve boyut sınırları.
5. İmza depolama, saklama ve silme politikası.
6. Rapor sürümü ve imza geçersizleştirme mekanizması.
7. İmzasız gönderim iş kuralları.
8. Teslim beyanı ve kişisel veri bilgilendirmesi.
9. Mevcut görev gönderim akışına zorunlu imza aşamasının entegrasyonu.
10. Önceki görevlerin geriye dönük uyumluluğu.
11. Rol ve organizasyon yetkileri.
12. Eşzamanlı kayıt ve gönderim güvenliği.
13. Revizyon sonrasında imza geçmişinin korunması.
14. Yerel test verileri ve manuel kabul yaklaşımı.

Teknik kararları kullanıcı onayına sun ve onayları PDD-019-A olarak arşivle.

Onay alınmadan yeni bağımlılık ekleme, migration oluşturma veya iş kurallarını değiştirme.

Onay alındıktan sonra yalnızca plan hazırlayıp durma. Backend, frontend, veritabanı, test ve dokümantasyon geliştirmelerini tamamla.

## 42. Nihai geliştirme raporu

Geliştirme tamamlandığında aşağıdaki bilgileri raporla:

- Tamamlanan işlevler
- Oluşturulan ve güncellenen dosyalar
- Backend endpointleri
- Veritabanı değişiklikleri
- Flyway migration durumu
- İmza güvenliği ve depolama yaklaşımı
- Rapor sürümleme ve imza geçersizleştirme
- Görev tamamlama ve sayaç entegrasyonu
- Rol ve organizasyon izolasyonu
- Backend test sonuçları
- Flutter test sonuçları
- Flutter analyze sonucu
- Regresyon testleri
- PDD arşivleme ve SHA-256 doğrulaması
- Bilinen sınırlılıklar
- Manuel kabul adımları
- Kalan çalışmalar
- Geçici süreçlerin ve portların durumu

Tamamlanmamış hiçbir işlevi tamamlanmış olarak raporlama.

PDD-019 kapsamındaki geliştirmeler tamamlandığında dur ve kullanıcı değerlendirmesini bekle.