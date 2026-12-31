# PDD-018 – İşlem Özeti ve Servis Raporu Yönetimi

## 1. Geliştirme amacı

ELEVORA Mobile projesinin dokuzuncu ana ekranı olan **İşlem Özeti ve Servis Raporu** ekranını frontend, backend, veritabanı, iş kuralları, güvenlik, test ve dokümantasyon katmanlarıyla birlikte geliştir.

Bu ekran yalnızca görsel bir Flutter arayüzü olmayacaktır. Önceki modüllerde oluşturulan gerçek verilerin bir araya getirildiği, teknisyenin yaptığı işlemleri doğruladığı ve görev tamamlama sürecini yönettiği işlevsel bir raporlama modülü olacaktır.

Paylaşılan Stitch ekran görselini temel tasarım referansı olarak kullan. Görseli mevcut proje mimarisine ve kurumsal tasarım diline uygun şekilde uygula.

## 2. PDD yaklaşımı ve zorunlu prompt arşivleme

Herhangi bir kod değişikliğinden önce bu promptun tamamını hiçbir bölümünü değiştirmeden, özetlemeden veya çıkarmadan aşağıdaki dosyaya kaydet:

`prompts/Modules/Reports/018-operation-summary-and-service-report.md`

Aşağıdaki işlemleri gerçekleştir:

- Promptun tamamını eksiksiz arşivle.
- Kaynak prompt ve arşiv dosyasının SHA-256 değerlerini karşılaştır.
- `prompts/README.md` dosyasını güncelle.
- Önceki PDD promptlarını değiştirme.
- PDD-018 ile ilişkili önceki PDD belgelerini belirle.
- Kullanıcıdan alınacak ek teknik kararları PDD-018-A olarak ayrı dosyada sakla.
- Sonraki revizyonları PDD-018-R01, PDD-018-R02 şeklinde ayrı arşivle.
- Stitch tasarım promptunu kendin üretme veya arşivlenmiş gibi gösterme.

Stitch tasarım promptu kullanıcı tarafından daha sonra sağlanacak ve ayrıca arşivlenecektir. Bu aşamada paylaşılan görsel tasarım referansı olarak kullanılacaktır.

## 3. Proje ortamı

Mevcut proje:

- Proje adı: ELEVORA Mobile
- Proje dizini: `C:\Mobil\ELEVORA Mobile`
- Frontend: Flutter ve Dart
- Backend: Java 17 ve Spring Boot
- Veritabanı: PostgreSQL 17
- Migration yönetimi: Flyway
- Mobil backend portu: 8082
- Mobil geliştirme veritabanı: `elevora_mobile_db`
- İzole entegrasyon test veritabanı: `elevora_auth_test`

Mevcut teknoloji sürümlerini ve proje bağımlılıklarını incele. Zorunlu olmadıkça sürüm yükseltmesi veya mimari değişiklik yapma.

Web CRM projesine müdahale etme. Mobil uygulama bağımsız çalışmaya devam edecektir.

## 4. Önceki geliştirmelerin incelenmesi

Kodlamaya başlamadan önce özellikle aşağıdaki PDD aşamalarını incele:

- PDD-008: Ana Sayfa.
- PDD-009: Görevlerim.
- PDD-010: Görev Detayı.
- PDD-011: Bakım İşlemi.
- PDD-012: Arıza ve Servis İşlemi.
- PDD-012-B: Yönetici saha işlemi yetkilendirmesi.
- PDD-013: Fotoğraf ve Belge Yönetimi.
- PDD-014: Malzeme ve Parça Yönetimi.
- PDD-015: Modül uygulaması ve doğrulaması.
- PDD-016: Türkçe karakter ve klavye desteği.
- PDD-017: Görev tamamlama, sayaç ve yönetici onay süreci.
- PDD-017-R01: Görevi Bitir düğmesi revizyonu.

Mevcut entity, DTO, repository, service, controller, provider, model, widget ve ekranları incele.

Aynı işlevi gerçekleştiren ikinci bir servis veya paralel görev yaşam döngüsü oluşturma.

## 5. Modül kapsamı

İşlem Özeti ve Servis Raporu ekranı aşağıdaki görev türlerinde ortak kullanılacaktır:

- Bakım.
- Arıza müdahalesi.
- Servis ve kontrol işlemleri.

Her görev türü için ayrı rapor ekranı oluşturma.

Tek bir dinamik ekran geliştir. Ekranın içeriği görev türüne, mevcut kayıtlara, görev durumuna ve kullanıcı yetkilerine göre değişsin.

Bu modül yeni bir bakım veya arıza işlemi başlatma ekranı değildir.

Önceki ekranlarda kaydedilmiş verilerin birleştirildiği, incelendiği, doğrulandığı ve raporlandığı ortak ekrandır.

## 6. Kurumsal tasarımın korunması

Paylaşılan Stitch görselini temel al.

Mevcut uygulamanın aşağıdaki tasarım özelliklerini koru:

- Koyu lacivert ana renk: `#102D4F`
- Turkuaz vurgu rengi: `#008F91`
- Açık gri arka plan: `#F5F7FA`
- Beyaz kart yüzeyleri.
- Mevcut tipografi.
- Yuvarlatılmış kart köşeleri.
- Çizgisel ikonlar.
- Kompakt bilgi kartları.
- Sabit üst uygulama çubuğu.
- Sabit alt işlem alanı.
- Beş sekmeli alt navigasyon.

Durum renkleri:

- Başarı: `#16A34A`
- Uyarı: `#D97706`
- Hata: `#DC2626`
- Bilgilendirme: `#2563EB`
- İkincil metin: `#64748B`
- Kenarlık: `#E2E8F0`

Yeni bir tasarım sistemi oluşturma.

Görselde bulunan örnek görev, müşteri, teknisyen, süre, istatistik ve malzeme bilgilerini üretim koduna sabit değer olarak ekleme.

## 7. Ekranın genel yerleşimi

Ekran aşağıdaki bölümlerden oluşmalıdır:

1. Üst uygulama çubuğu.
2. Görev tamamlama aşamaları.
3. Görev özet kartı.
4. Rapor hazırlık durumu.
5. İşlem istatistikleri.
6. Çalışma zamanı bilgileri.
7. Müşteri ve asansör bilgileri.
8. Kontrol listesi özeti.
9. Arıza ve uygunsuzluklar.
10. Gerçekleştirilen işlemler.
11. Malzeme ve parça özeti.
12. Fotoğraf ve belge özeti.
13. Asansörün son teknik durumu.
14. Son kontrol ve test sonuçları.
15. Servis raporu açıklaması.
16. Müşteriye iletilecek öneriler.
17. Takip işlemi gereksinimi.
18. Rapor doğrulama kontrol listesi.
19. Teknisyen beyanı.
20. Servis raporu ön izleme.
21. Kayıt durumu.
22. Bilgilendirme kartı.
23. Sabit alt işlem alanı.
24. Sabit alt navigasyon çubuğu.

Ana içerik dikey olarak kaydırılabilir olmalıdır.

Uzun bilgi bölümlerinde açılır kapanır kartlar kullanılmalıdır.

## 8. Üst uygulama çubuğu

Başlık:

**İşlem Özeti ve Rapor**

Sol tarafta geri dönüş oku, sağ tarafta mevcut tasarımla uyumlu bildirim ikonu bulunmalıdır.

Geri dönüş işlemi kullanıcının geldiği ekrana yönlendirmelidir.

Kaydedilmemiş değişiklikler varsa doğrudan çıkışa izin verme.

Henüz geliştirilmemiş bildirim ekranını çalışıyormuş gibi gösterme. Mevcut bildirim navigasyon davranışını koru.

## 9. Görev tamamlama aşamaları

Dört aşamalı yatay ilerleme göstergesi oluştur:

- İşlem.
- Rapor.
- İmza.
- Onay.

Her aşamanın durumu gerçek backend verisine dayanmalıdır.

Raporun hazırlanması müşteri imzasının alındığı anlamına gelmez.

Müşteri imzasının alınması yönetici onayı anlamına gelmez.

Yönetici onayı gerçekleşmeden son aşamayı tamamlanmış gösterme.

İmza modülü henüz geliştirilmediğinden sahte imza kaydı veya tamamlanmış imza aşaması oluşturma.

## 10. Görev özet kartı

Mevcut ortak görev özet bileşenini mümkün olduğunca yeniden kullan.

Gösterilecek bilgiler:

- Görev numarası.
- Görev türü.
- Görev başlığı.
- Müşteri.
- Bina veya konum.
- Asansör.
- Görevlendirilen personel.
- Görev tarihi.
- Öncelik.
- Güncel görev durumu.

Mobil veritabanında müşteri veya asansör detayları bulunmuyorsa sahte isim, adres veya teknik özellik üretme.

Mevcut erişilebilir bilgileri göster. Eksik alanları uygun bir ifadeyle belirt.

CRM'den veri çekme.

## 11. Rapor hazırlık durumu

Dinamik bir rapor hazırlık göstergesi oluştur.

Örnek zorunlu bölümler:

- Görev bilgileri.
- Teknik işlem kayıtları.
- Kontrol ve test kayıtları.
- Malzeme ve parça kayıtları.
- Fotoğraf ve belge gereksinimleri.
- Son teknik değerlendirme.
- Servis raporu açıklaması.
- Teknisyen beyanı.

Hangi bölümlerin zorunlu olduğunu görev türüne ve mevcut iş kurallarına göre belirle.

Hazırlık yüzdesi gerçek tamamlanan zorunlu bölümler üzerinden hesaplanmalıdır.

Formun tamamlanmış olması bütün teknik kontrollerin başarılı olduğu anlamına gelmemelidir.

Backend doğrulaması esas alınmalıdır. Flutter tarafında hesaplanan gösterge backend kararını geçersiz kılamaz.

Eksik Bilgileri Gör bağlantısı kullanıcıyı ilgili bölüme yönlendirmelidir.

## 12. İşlem istatistikleri

İki sütunlu dört kompakt istatistik kartı oluştur:

- Çalışma Süresi.
- Kontrol Maddeleri.
- Malzeme Kullanımı.
- Ekli Dosyalar.

Bütün değerleri gerçek kayıtlardan hesapla.

Farklı ölçü birimlerindeki malzemeleri tek bir toplam miktar altında toplama.

Örneğin 2 adet sensör ile 3 metre kabloyu 5 adet malzeme olarak gösterme.

Bunun yerine kullanım kaydı sayısını veya birim bazında doğru miktarları göster.

Mantıksal olarak silinmiş dosyaları ve malzeme kayıtlarını aktif rapor istatistiklerine dahil etme.

Geçmiş onay gönderimlerine ait değişmez kayıtları koru.

## 13. Çalışma zamanı ve sayaç yönetimi

PDD-017 ve PDD-017-R01 kapsamında geliştirilen sayaç altyapısını aynen koru.

Mevcut alanları ve servisleri kullan:

- Birikmiş çalışma süresi.
- Aktif çalışma aralığı başlangıcı.
- Göreve başlama zamanı.
- Ara verme ve devam etme geçmişi.
- Onaya gönderim zamanı.

Aşağıdaki bilgileri göster:

- Göreve başlama zamanı.
- Aktif çalışma süresi.
- Toplam mola süresi.
- Teknik işlem bitiş zamanı, mevcutsa.
- Toplam çalışma süresi.

Çalışma süresini yalnızca ilk başlangıç zamanı ile telefonun güncel saati arasındaki fark üzerinden hesaplama.

Onay bekleme süresini çalışma süresine ekleme.

Rapor ekranının açılması tek başına görevi duraklatmamalı, bitirmemeli veya tamamlamamalıdır.

Rapor ekranından çıkılması da görev durumunu değiştirmemelidir.

Onaya gönderim başarılı olduğunda sayaç mevcut PDD-017 kurallarına göre durmalıdır.

Başarısız gönderimlerde yanlış görev durumu veya durdurulmuş sayaç oluşturma.

## 14. Müşteri ve asansör bilgileri

Açılır kapanır bilgi kartı oluştur.

Mevcut görev verisinde bulunması halinde aşağıdaki bilgileri göster:

- Müşteri adı.
- Bina.
- Adres.
- Asansör adı.
- Asansör kodu.
- Asansör tipi.
- Kapasite.
- Durak sayısı.

Bu ekran üzerinden müşteri ve asansör ana kayıtlarının düzenlenmesine izin verme.

Mevcut olmayan verileri uydurma.

## 15. Kontrol listesi özeti

PDD-011 ve PDD-012 kontrol listesi altyapısını kullan.

Gösterilecek bilgiler:

- Toplam kontrol maddesi.
- Cevaplanan kontrol maddesi.
- Uygun sonuçlar.
- Uygunsuz sonuçlar.
- Kontrol edilmemiş maddeler.
- Uygulanamaz sonuçlar.
- Gerçekleştirilemedi sonuçları.

İlk kontrol sonucuyla müdahale sonrası doğrulama sonucunu birbirine karıştırma.

Gerçekleştirilemedi sonucunu başarılı kontrol olarak değerlendirme.

Uygulanamaz sonuçlarında mevcut gerekçe ve yetkilendirme kurallarını koru.

Tüm Kontrol Maddelerini Gör ve Düzenle bağlantıları ilgili bakım veya arıza ekranına yönlendirmelidir.

Onay bekleyen veya tamamlanmış görevlerde düzenleme bağlantıları salt okunur davranmalıdır.

## 16. Arıza ve uygunsuzluk özeti

Görev türüne göre dinamik içerik göster.

Bakım görevlerinde:

- Tespit edilen uygunsuzluklar.
- Uygunsuzluk açıklamaları.
- Önem derecesi.
- Güvenlik etkisi.
- Müdahale durumu.
- Son doğrulama sonucu.

Arıza görevlerinde:

- Bildirilen arıza.
- Arıza kategorisi.
- Tespit edilen neden.
- Müdahale açıklaması.
- Arızanın güncel durumu.
- Son kontrol sonucu.
- Takip gereksinimi.

Arızanın müdahale edilmiş olması arızanın kesin olarak giderildiği anlamına gelmemelidir.

Çözülmemiş kritik uygunsuzlukları belirgin şekilde göster.

Mevcut uygunsuzluk geçmişini silme veya değiştirme.

## 17. Gerçekleştirilen işlemler

Gerçek işlem kayıtlarına dayanan kronolojik bir zaman çizelgesi oluştur.

Gösterilebilecek işlemler:

- Görevin başlatılması.
- Teknik inceleme.
- Kaydedilen arıza tespiti.
- Kaydedilen müdahaleler.
- Malzeme kullanımı.
- Parça değişimi.
- Fotoğraf ve belge eklenmesi.
- Ara verme.
- Devam etme.
- Son kontrol.
- Rapor kaydı.
- Onaya gönderim.
- Revizyon ve onay işlemleri.

Yalnızca sistemde gerçekten kaydedilmiş olayları göster.

İşlem zamanı bulunmuyorsa sahte saat bilgisi üretme.

Teknik işlemin gerçekleşme zamanı ile veritabanına kayıt zamanı arasındaki farkı koru.

## 18. Malzeme ve parça özeti

PDD-014 kapsamında geliştirilen mevcut malzeme ve parça yönetimi altyapısını kullan.

Aşağıdaki bilgileri göster:

- Kullanılan malzemeler.
- Malzeme kodları.
- Kullanım miktarları.
- Ölçü birimleri.
- Değiştirilen parçalar.
- Eski seri numaraları.
- Yeni seri numaraları.
- Ek malzeme ihtiyaçları.
- İlgili açıklamalar.

Parça değişimine bağlı malzeme kullanımını iki kez sayma.

Fiyat, maliyet, fatura veya finansal bilgi ekleme.

Malzeme ve Parçaları Düzenle bağlantısı mevcut PDD-014 ekranına yönlendirmelidir.

Yeni bir malzeme ekleme formu oluşturma.

## 19. Fotoğraf ve belge özeti

PDD-013 kapsamında geliştirilen dosya yönetimi altyapısını kullan.

Gösterilecek bilgiler:

- Aktif fotoğraf sayısı.
- Aktif belge sayısı.
- Fotoğraf ön izlemeleri.
- Dosya adı.
- Kategori.
- Dosya boyutu.
- İlgili kontrol maddesi, mevcutsa.
- Belge görüntüleme işlemi.

Ön izlemelerde mevcut yetkilendirilmiş dosya erişim mekanizmasını kullan.

Dosyaların fiziksel depolama yollarını istemciye gönderme.

Başka organizasyona ait dosyalara erişimi engelle.

Fotoğraf ve Belgeleri Düzenle bağlantısı mevcut PDD-013 ekranına yönlendirmelidir.

Bu ekran içerisinde kamera ve belge yükleme arayüzünü yeniden geliştirme.

## 20. Asansörün son teknik durumu

Aşağıdaki değerlendirme seçeneklerini destekle:

- Kullanıma Uygun.
- Ek Müdahale Gerekiyor.
- Kullanım Dışı.
- Değerlendirme Bekliyor.

Mevcut bakım ve arıza modüllerindeki teknik değerlendirme alanlarını incele.

Bu alanlar için ikinci ve çelişkili bir doğruluk kaynağı oluşturma.

Mevcut teknik değerlendirmelerin rapor durumlarına nasıl eşleneceğini kodlamadan önce belirle.

Asansörün kullanıma uygun olduğunu varsayılan olarak seçme.

Teknisyenin açık doğrulaması olmadan olumlu teknik değerlendirme oluşturma.

Aşağıdaki güvenlik kurallarını koru:

- Çözülmemiş kritik uygunsuzluklarda Kullanıma Uygun seçilemez.
- Başarısız zorunlu güvenlik kontrollerinde Kullanıma Uygun seçilemez.
- Gerçekleştirilemedi sonucu bulunan kontrollerde mevcut kısıtlamalar korunur.
- Sınıflandırılmamış güvenlik kontrollerinde PDD-012 kuralları korunur.
- Geçici müdahale veya çözülmemiş arıza kesin teknik başarı olarak gösterilemez.
- Güvenlik açısından kısıtlayıcı değerlendirmeler, mevcut iş kuralları izin verdiğinde gerekli gerekçelerle raporlanabilmelidir.

Rapor resmi periyodik kontrol belgesi veya yasal uygunluk sertifikası değildir.

## 21. Son kontrol ve test sonuçları

Mevcut dinamik kontrol listesi altyapısından aşağıdaki bilgileri getir:

- Müdahale sonrası kontroller.
- Fonksiyon testleri.
- Değiştirilen parçanın çalışma kontrolü.
- Uygunsuzlukların yeniden değerlendirilmesi.
- Gerekli güvenlik kontrolleri.

Sonuçlar mevcut veri modelindeki karşılıkları korunarak gösterilmelidir.

Gerçekleştirilmemiş bir testi otomatik olarak başarılı kabul etme.

Görev türünden bağımsız sabit bir teknik kontrol listesi oluşturma.

## 22. Servis raporu açıklaması

Çok satırlı Türkçe metin giriş alanı oluştur.

Başlık:

**Servis Raporu Açıklaması**

Yer tutucu:

Gerçekleştirilen işlemleri ve teknik değerlendirmelerinizi açıklayınız...

Önerilen karakter sınırı: 2000.

Karakter sayacı göster.

Frontend ve backend doğrulamaları tutarlı olmalıdır.

Türkçe karakterleri ve Unicode desteğini koru.

Kullanıcının yazmadığı teknik açıklamaları otomatik üretme.

Önceki işlem kayıtlarını teknisyen tarafından doğrulanmış rapor açıklaması gibi gösterme.

## 23. Müşteriye iletilecek öneriler

İsteğe bağlı çok satırlı açıklama alanı oluştur.

Mevcut iş kurallarıyla uyumlu şekilde aşağıdaki öneri türlerini desteklemeyi değerlendir:

- Takip kontrolü öneriliyor.
- Ek teknik müdahale gerekiyor.
- Yedek parça temini gerekiyor.
- Güvenlik nedeniyle kullanım kısıtlaması bildirildi.
- Ek öneri bulunmuyor.

Birbiriyle çelişen seçeneklere izin verme.

Örneğin Ek öneri bulunmuyor seçeneği ile ek müdahale gerekiyor seçeneği aynı anda seçilememelidir.

Güvenlik uyarılarını normal önerilerden görsel olarak ayır.

Bir güvenlik uyarısının müşteriye gerçekten iletildiği doğrulanmadan iletilmiş gibi kayıt oluşturma.

## 24. Takip işlemi gereksinimi

Açılır kapanır takip işlemi kartı oluştur.

Seçenekler:

- Evet.
- Hayır.
- Değerlendirme Bekliyor.

Evet seçildiğinde:

- Takip nedeni.
- Önerilen ziyaret tarihi.
- Önerilen öncelik.
- Gerekli malzeme veya parça.
- Ek açıklama.

Mevcut bakım ve arıza takip alanlarıyla veri tekrarına neden olma.

Geçici müdahale, giderilemeyen arıza ve ek değerlendirme gerektiren durumlarda mevcut zorunlu takip kurallarını koru.

Teknisyene yeni görev oluşturma veya başka personele görev atama yetkisi verme.

Takip önerisi oluşturulması yeni bir görev oluşturulduğu anlamına gelmemelidir.

## 25. Rapor doğrulama kontrol listesi

Backend tarafından belirlenen zorunlu rapor gereksinimlerini göster.

Her bölüm için aşağıdaki durumları destekle:

- Tamamlandı.
- Eksik.
- Uygulanamaz.
- Doğrulama gerekiyor.

Eksik bölümlerin yanında Tamamla bağlantısı bulunmalıdır.

Bağlantı ilgili forma veya düzenleme ekranına yönlendirmelidir.

Malzeme kullanılmaması geçerli bir durumsa malzeme eksikliği hatası oluşturma.

Fotoğraf veya belge zorunluluğu mevcut iş kurallarına göre belirlenmelidir.

Her görev için yapay olarak fotoğraf, belge veya malzeme zorunluluğu oluşturma.

PDD-013 son kanıt koruma kurallarını değiştirme.

## 26. Teknisyen beyanı

Bir onay kutusu oluştur.

Beyan metni:

Görev kapsamında gerçekleştirdiğim işlemleri, kullanılan malzemeleri ve teknik değerlendirmeleri kontrol ettim. Rapordaki bilgilerin gerçekleştirdiğim işlemleri doğru şekilde yansıttığını onaylıyorum.

Bu onay varsayılan olarak işaretlenmemelidir.

Beyan kaydında aşağıdaki bilgileri korumayı değerlendir:

- Beyanı veren kullanıcı.
- Beyan zamanı.
- İlgili görev.
- İlgili rapor sürümü.

Raporun önemli içeriği değiştiğinde önceki beyan geçersiz hale gelmeli ve yeniden doğrulama istenmelidir.

Kontrol listesi, malzeme, fotoğraf, teknik değerlendirme veya rapor açıklaması değişikliklerinin beyan üzerindeki etkisini backend tarafında da doğrula.

Teknisyen beyanı müşteri imzası veya yönetici onayı yerine geçmez.

## 27. Servis raporu ön izleme

Servis Raporu Ön İzleme kartı oluştur.

Gösterilecek bilgiler:

- Rapor numarası.
- Rapor türü.
- Hazırlayan personel.
- Rapor tarihi.
- Rapor durumu.

Raporu Ön İzle düğmesi işlevsel olmalıdır.

Bu aşamada mevcut ekran içerisinde modal, dialog veya uygun bir salt okunur ön izleme bileşeni kullanılabilir.

Ön izleme aşağıdaki gerçek verileri içermelidir:

- ELEVORA logosu.
- Görev bilgileri.
- Müşteri ve asansör bilgileri.
- Teknisyen bilgileri.
- Çalışma süresi.
- Kontrol sonuçları.
- Arıza ve uygunsuzluklar.
- Gerçekleştirilen işlemler.
- Malzemeler ve parçalar.
- Fotoğraf ve belge kayıtları.
- Son teknik değerlendirme.
- Rapor açıklaması.
- Müşteri önerileri.
- Takip gereksinimi.
- İmza ve onay durumları.

Taslak raporun taslak olduğu açıkça belirtilmelidir.

Henüz alınmamış müşteri imzasını veya yönetici onayını varmış gibi gösterme.

Bu aşamada ayrı bir kapsamlı PDF üretim, indirme, paylaşma veya yazdırma modülü geliştirme.

## 28. Taslak kaydetme

Taslak Kaydet düğmesi gerçek backend kaydı oluşturmalıdır.

Aşağıdaki davranışları destekle:

- Yeni rapor taslağı oluşturma.
- Mevcut rapor taslağını güncelleme.
- Kaydedilmiş raporu yeniden açma.
- Kaydetme sırasında yükleniyor durumu.
- Başarılı kayıt bildirimi.
- Başarısız kayıt bildirimi.
- Son kayıt zamanı.
- Kaydedilmemiş değişiklik göstergesi.

Taslak kaydetmek görevi tamamlamamalı, sayacı durdurmamalı veya yönetici onayı oluşturmamalıdır.

Eşzamanlı düzenleme durumlarında veri kaybını önle.

Mevcut optimistic locking yaklaşımını incele ve uygun şekilde yeniden kullan.

## 29. PDD-017 görev tamamlama entegrasyonu

Bu bölüm kritik öneme sahiptir.

PDD-017 ve PDD-017-R01 kapsamında çalışan aşağıdaki işlemleri koru:

- Görevi Başlat.
- Ara Ver.
- Göreve Devam Et.
- Görevi Bitir.
- Onaya Gönder.
- Yönetici onayı bekleme.
- Revizyona başlama.
- Görev tamamlama.
- Sayaç yönetimi.
- Gönderim anlık içerik kaydı.
- Bildirim kayıtları.
- Mükerrer gönderim koruması.

Mevcut Görevi Bitir düğmesini kaldırma veya erişilemez hale getirme.

Bakım ve arıza ekranlarındaki İşlem Özetine Geç işlemini yeni rapor ekranıyla ilişkilendir.

Görevi Bitir işlemi, gerekli rapor kontrollerinin gerçekleştirilmesini sağlayacak şekilde mevcut akışla bütünleştirilmelidir.

Yeni bir görev tamamlama endpointi oluşturarak mevcut `/submit` işlevini tekrar etme.

Onaya gönderim işlemi mevcut backend transaction ve güvenlik kurallarını kullanmalıdır.

Rapor verilerinin gönderim anındaki değişmez içerik kaydına dahil edilmesini değerlendir.

Raporun daha sonra düzenlenmesi önceki onay gönderimlerinin içeriğini değiştirmemelidir.

## 30. Müşteri imzası aşamasına geçiş

Stitch tasarımında ana işlem düğmesi:

**İmza Aşamasına Geç**

Ancak müşteri imzası modülü henüz geliştirilmemiştir.

Bu nedenle aşağıdaki kuralları uygula:

- Sahte müşteri imzası oluşturma.
- Müşteri imzası alınmış gibi gösterme.
- Henüz bulunmayan bir ekrana bozuk navigasyon oluşturma.
- PDD-017-R01 kapsamında çalışan mevcut onaya gönderme akışını işlevsiz bırakma.
- Kullanıcının mevcut görevlerini tamamlayamamasına neden olma.

Geçici olarak mevcut onaya gönderim akışının nasıl korunacağını ve ileride imza modülü eklendiğinde rapor ekranına nasıl bağlanacağını kodlamadan önce teknik karar olarak kullanıcıya sun.

Müşteri imzasının zorunlu olup olmayacağına kendin karar verme.

Bu aşamada müşteri imzası ekranını geliştirme.

## 31. Yönetici yetkileri

Mevcut COMPANY_ADMIN ve FIELD_PERSONNEL yetki kurallarını koru.

PDD-012-B kapsamında tanımlanan yönetici saha işlemi yetkilerini incele.

Aşağıdaki kuralları uygula:

- Saha personeli yalnızca kendisine atanmış ve yetkili olduğu görevlerin raporlarını düzenleyebilir.
- Yönetici mevcut yetkilerinin dışında yeni saha işlemi düzenleme yetkisi kazanamaz.
- Yönetici görüntüleme yetkileri mevcut kurallara göre korunur.
- Başka organizasyona ait raporlara erişilemez.
- Görev ataması değiştiğinde eski personelin düzenleme yetkisi yeniden doğrulanmalıdır.
- Onay bekleyen ve tamamlanmış raporlar salt okunur olmalıdır.
- Revizyon istenen görevlerde düzenleme yalnızca mevcut revizyon başlatma kurallarına göre açılmalıdır.
- Yönetici kendi gerçekleştirdiği görevi onaylayamaz.

Bu ekran üzerinden yeni yönetici onay ekranı oluşturma.

## 32. Alt işlem alanı

Stitch tasarımına uygun sabit alt işlem alanı oluştur.

İkincil işlem:

**Taslak Kaydet**

Ana işlem:

PDD-018-A kapsamında onaylanacak geçiş kararına uygun olarak İmza Aşamasına Geç veya mevcut onaya gönderim akışıyla uyumlu işlem.

Zorunlu bilgiler eksik olduğunda kullanıcıya neden devam edemediğini açıkça göster.

Yükleniyor durumunda tekrar tıklamaları engelle.

Salt okunur görevlerde düzenleme ve gönderim işlemlerini gösterme.

Alt işlem alanı klavye açıldığında ekran taşmasına neden olmamalıdır.

## 33. Alt navigasyon çubuğu

Mevcut beş sekmeli navigasyon yapısını aynen koru:

- Ana Sayfa.
- Görevler.
- Takvim.
- Müşteriler.
- Ayarlar.

Görevler sekmesi aktif olmalıdır.

Yeni bir Raporlar sekmesi ekleme.

Mevcut ikonları, navigasyon sırasını ve tasarım dilini değiştirme.

## 34. Kaydedilmemiş değişiklikler

Kullanıcı raporu kaydetmeden ekrandan ayrılmak isterse onay penceresi göster.

Başlık:

**Kaydedilmemiş Rapor**

Seçenekler:

- İşleme Dön.
- Taslak Kaydet ve Çık.
- Kaydetmeden Çık.

Kaydetme başarısız olursa kullanıcı mevcut ekranda kalmalıdır.

Android geri tuşu, üst geri oku ve alt navigasyon üzerinden gerçekleşen çıkışları dikkate al.

Mevcut dirty-state koruma yaklaşımını yeniden kullan.

## 35. Backend mimarisi

Mevcut katmanlı Spring Boot mimarisini koru.

Gerektiğinde aşağıdaki katmanlarda geliştirme yap:

- Controller.
- Service.
- Service implementation.
- Repository.
- Entity.
- Request DTO.
- Response DTO.
- Mapper.
- Validation.
- Security.
- Exception handling.

Rapor ekranının verilerini birleştiren ortak bir backend servis katmanı oluştur.

Mevcut bakım, arıza, malzeme, fotoğraf, görev ve onay servislerindeki iş kurallarını kopyalama.

Organizasyon izolasyonu ve görev yetkilendirmesi backend tarafında zorunlu olmalıdır.

İstemciden gelen organizasyon, teknisyen veya görev sahibi bilgilerine doğrulamadan güvenme.

## 36. API sözleşmesi

Mevcut API yapısını incele.

Önerilen endpoint yapısı:

- `GET /api/tasks/{taskId}/report`
- `PUT /api/tasks/{taskId}/report/draft`
- `GET /api/tasks/{taskId}/report/readiness`
- `GET /api/tasks/{taskId}/report/preview`

Gerekiyorsa rapor taslağı oluşturma ve teknisyen beyanı için mevcut mimariye uygun ek endpointleri değerlendir.

Mevcut görev onaya gönderim endpointi korunmalıdır:

- `POST /api/tasks/{taskId}/submit`

Bu endpointler öneridir. Kodlamadan önce mevcut API'lerle çakışma veya gereksiz tekrar olup olmadığını kontrol et.

API sözleşmesinde aşağıdakileri belgele:

- HTTP metodu.
- Endpoint.
- Yetkili roller.
- Request alanları.
- Response alanları.
- Doğrulama kuralları.
- Hata kodları.
- Örnek JSON.
- Görev durumu kısıtlamaları.

Mevcut hata yanıtı standardını koru.

## 37. Veritabanı tasarımı

Mevcut veritabanını ve Flyway migration dosyalarını incele.

Son bilinen migration V8'dir. Gerçek durumu doğrula.

Rapor taslakları için yeni tablo gerekip gerekmediğini değerlendir.

Önerilen rapor alanları:

- Rapor kimliği.
- Organizasyon kimliği.
- Görev kimliği.
- Rapor numarası.
- Rapor türü.
- Hazırlayan kullanıcı.
- Rapor açıklaması.
- Müşteri önerileri.
- Teknik değerlendirme ilişkisi.
- Takip gereksinimi ilişkisi.
- Teknisyen beyanı.
- Beyan zamanı.
- Beyan sürümü.
- Rapor sürümü.
- Oluşturulma zamanı.
- Güncellenme zamanı.

Bu alanları doğrudan yeni tabloya eklemeye başlama.

Önce mevcut tablolarda bulunan bilgileri belirle.

Teknik değerlendirme, takip bilgisi, görev durumu ve onay kayıtlarının gereksiz kopyalarını oluşturma.

Aktif rapor taslağı ile geçmiş değişmez gönderim kayıtlarını birbirinden ayır.

Organizasyon ve görev izolasyonunu veritabanı kısıtlarıyla destekle.

## 38. Flyway migration

Yeni migration gerekiyorsa ve mevcut son sürüm gerçekten V8 ise V9 migration oluşturmayı değerlendir.

Önerilen isim:

`V9__operation_summary_and_service_report.sql`

Migration oluşturmadan önce kullanıcı onayı al.

Kurallar:

- Önceki migration dosyalarını değiştirme.
- Mevcut verileri silme.
- Flyway geçmişini değiştirme.
- Mevcut görevleri ve onay kayıtlarını koru.
- Önce izole test veritabanında doğrula.
- Migration başarısız olursa yerel geliştirme veritabanına uygulama.
- Yerel geliştirme veritabanına uygulama için açık kullanıcı onayı al.
- CRM veritabanına müdahale etme.

Veri sözlüğü, ERD ve migration belgelerini güncelle.

## 39. Rapor sürümü ve veri bütünlüğü

Raporun her önemli değişikliğinde sürüm kontrolü yapılmalıdır.

Aşağıdaki durumları değerlendir:

- Aynı raporun iki farklı cihazda düzenlenmesi.
- Rapor açıkken kontrol listesinin değiştirilmesi.
- Malzeme kayıtlarının değiştirilmesi.
- Fotoğraf veya belgenin silinmesi.
- Teknik değerlendirme değişikliği.
- Teknisyen beyanından sonra raporun değiştirilmesi.
- Onaya gönderim sırasında eşzamanlı değişiklik yapılması.

Raporun geçerliliğini etkileyen değişiklikler backend tarafından tespit edilmelidir.

Eski rapor sürümü üzerinden geçersiz onaya gönderime izin verme.

Mevcut PDD-017 değişmez gönderim içeriği yaklaşımını koru.

## 40. Flutter mimarisi

Mevcut Flutter katmanlarını kullan:

- Models.
- Services.
- Repositories.
- Providers.
- Screens.
- Widgets.
- Core.

Önerilen ekran dosyası:

`frontend/lib/screens/tasks/operation_summary_screen.dart`

Mevcut isimlendirme standardı farklıysa ona uy.

Tek bir devasa widget içerisinde bütün işlevleri toplama.

Aşağıdaki bileşenleri gerektiğinde yeniden kullanılabilir widget olarak geliştir:

- Rapor aşama göstergesi.
- Rapor hazırlık kartı.
- İstatistik kartları.
- Kontrol listesi özeti.
- Malzeme özeti.
- Fotoğraf ve belge özeti.
- Teknik değerlendirme kartı.
- Rapor açıklama alanı.
- Teknisyen beyanı.
- Doğrulama kontrol listesi.
- Sabit işlem alanı.

Mevcut ortak görev kartı, sayaç ve navigasyon widgetlarını yeniden kullan.

## 41. Veri yenileme ve ekranlar arası geçiş

Kullanıcı rapor ekranından bakım, arıza, fotoğraf veya malzeme ekranına gidip değişiklik yaptığında rapor ekranına dönünce veriler yeniden alınmalıdır.

Eski istatistiklerin ekranda kalmasına izin verme.

Aşağıdaki durumları doğru yönet:

- İlk yükleme.
- Yeniden yükleme.
- Boş kayıt.
- Ağ hatası.
- Yetki hatası.
- Oturum süresinin dolması.
- Sunucu doğrulama hatası.
- Eşzamanlı kayıt çakışması.

Ağ hatasında sahte başarı mesajı gösterme.

Gerçek backend kaydı gerçekleşmeden raporu kaydedilmiş olarak işaretleme.

## 42. Türkçe dil ve karakter desteği

PDD-016 kapsamında geliştirilen Türkçe yerelleştirme altyapısını koru.

Bütün kullanıcı arayüzü metinleri Türkçe olmalıdır.

Aşağıdaki karakterleri eksiksiz destekle:

`ç, Ç, ğ, Ğ, ı, I, i, İ, ö, Ö, ş, Ş, ü, Ü`

Rapor açıklaması ve müşteri önerileri kaydedilirken özgün metin değiştirilmemelidir.

Arama normalizasyonu yalnızca arama karşılaştırmalarında kullanılmalıdır.

Türkçe karakterleri engelleyen giriş filtreleri ekleme.

## 43. Güvenlik ve kişisel veriler

Aşağıdaki güvenlik kontrollerini gerçekleştir:

- JWT doğrulaması.
- Rol kontrolü.
- Organizasyon izolasyonu.
- Görev ataması kontrolü.
- Görev durumu kontrolü.
- IDOR koruması.
- Dosya erişim yetkilendirmesi.
- Girdi uzunluğu doğrulaması.
- Parametreli veritabanı sorguları.
- Eşzamanlı güncelleme koruması.
- Mükerrer gönderim koruması.
- Geçmiş kayıt bütünlüğü.

Raporlarda gereksiz kişisel veri gösterme.

Token, parola, fiziksel dosya yolu ve hassas yapılandırma bilgilerini loglama.

Müşteri raporuna finansal veya şirket içi gizli bilgileri otomatik ekleme.

## 44. Backend testleri

En az aşağıdaki senaryoları kapsayan otomatik testler oluştur:

1. Bakım görevi raporunun getirilmesi.
2. Arıza görevi raporunun getirilmesi.
3. Servis görevi raporunun getirilmesi.
4. Yetkisiz görev erişiminin engellenmesi.
5. Başka organizasyon raporuna erişimin engellenmesi.
6. Taslak rapor oluşturulması.
7. Taslak rapor güncellenmesi.
8. Türkçe açıklama kaydedilmesi.
9. Rapor açıklaması uzunluk doğrulaması.
10. Zorunlu alanların doğrulanması.
11. Rapor hazırlık oranının doğru hesaplanması.
12. Kritik uygunsuzlukta olumlu teknik değerlendirme engeli.
13. Gerçekleştirilemedi sonucunun doğru değerlendirilmesi.
14. Malzeme miktarlarının birim bazında hesaplanması.
15. Parça değişiminin iki kez sayılmaması.
16. Silinmiş dosyaların aktif rapora dahil edilmemesi.
17. Teknisyen beyanının kaydedilmesi.
18. Rapor değiştiğinde beyanın geçersizleşmesi.
19. Eşzamanlı rapor güncellemesi.
20. Eski rapor sürümüyle gönderim engeli.
21. Onay bekleyen raporun düzenlenememesi.
22. Tamamlanmış raporun düzenlenememesi.
23. Revizyon kurallarının korunması.
24. Taslak kaydında sayacın durmaması.
25. Rapor ekranının açılmasının görev durumunu değiştirmemesi.
26. Başarılı gönderimde sayacın durması.
27. Başarısız gönderimde görev durumunun korunması.
28. Mükerrer gönderimin engellenmesi.
29. Geçmiş gönderim içeriğinin değişmemesi.
30. Yönetici öz onay engelinin korunması.
31. Mevcut yönetici saha işlemi yetkilerinin korunması.
32. Sahte imza veya onay kaydı oluşturulmaması.

Testleri yalnızca başarı mesajı kontrolüyle sınırlama. Veritabanı ve iş kuralı sonuçlarını da doğrula.

## 45. Flutter testleri

Aşağıdaki unit ve widget testlerini oluştur:

- Rapor ekranının açılması.
- Bakım ve arıza içeriklerinin dinamik gösterilmesi.
- Gerçek istatistiklerin gösterilmesi.
- Yükleniyor durumu.
- Boş kayıt durumu.
- Ağ hatası.
- Taslak kaydetme.
- Kaydetme başarısızlığı.
- Kaydedilmemiş değişiklik uyarısı.
- Teknik değerlendirme seçenekleri.
- Kritik uygunsuzluk uyarısı.
- Teknisyen beyanı.
- Eksik rapor doğrulaması.
- Salt okunur rapor görünümü.
- Malzeme ve fotoğraf ekranlarına yönlendirme.
- Düzenleme ekranından dönünce verilerin yenilenmesi.
- Rapor ön izleme.
- Mevcut Görevi Bitir işleminin korunması.
- Sabit alt navigasyon.
- Küçük ekranlarda taşma kontrolü.
- Türkçe karakter desteği.

Mevcut testleri silme veya başarısız testleri devre dışı bırakarak başarılı sonuç üretme.

## 46. Manuel kabul senaryoları

Kullanıcının emülatörde kendisinin uygulayabileceği adım adım manuel kabul senaryoları hazırla.

Özellikle aşağıdaki akışları belgele:

**Senaryo 1 – Bakım raporu**

Görevi aç, bakım kayıtlarını tamamla, işlem özeti ekranına geç, verileri kontrol et ve taslak kaydet.

**Senaryo 2 – Arıza raporu**

Arıza müdahalesi, malzeme ve fotoğraf kayıtlarını oluştur. Rapor ekranında bütün bilgilerin doğru gösterildiğini doğrula.

**Senaryo 3 – Eksik rapor**

Zorunlu alanı boş bırak. Eksik bilgi uyarısının gösterildiğini ve geçersiz gönderimin engellendiğini kontrol et.

**Senaryo 4 – Sayaç**

Rapor ekranına geç, taslak kaydet, geri dön ve sayacın mevcut görev durumuna uygun şekilde çalıştığını kontrol et.

**Senaryo 5 – Onaya gönderim**

Geçerli rapor üzerinden mevcut onaya gönderim akışını tamamla. Sayacın durduğunu, görevin yönetici onayı beklediğini ve raporun salt okunur hale geldiğini doğrula.

**Senaryo 6 – Veri yenileme**

Rapor ekranından malzeme veya fotoğraf ekranına git. Bir kaydı değiştir ve rapora dön. Güncel verilerin gösterildiğini kontrol et.

**Senaryo 7 – Türkçe karakterler**

Rapor açıklamasına Türkçe karakter içeren bir metin yaz, kaydet ve uygulamayı yeniden aç.

Bu manuel testleri emülatörde kendin gerçekleştirme.

## 47. Dokümantasyon

Aşağıdaki dizini oluştur:

`docs/modules/operation-summary-report/`

Aşağıdaki belgeleri hazırla:

- `01-overview.md`
- `02-requirements.md`
- `03-architecture.md`
- `04-business-rules.md`
- `05-api-contract.md`
- `06-database-mapping.md`
- `07-security-and-authorization.md`
- `08-test-results.md`
- `09-manual-acceptance.md`
- `10-design-decisions.md`
- `11-task-workflow-integration.md`

Ayrıca:

- Ana README dosyasını güncelle.
- Prompt indeksini güncelle.
- Gereksinim izlenebilirlik matrisini güncelle.
- Gerekliyse ERD'yi güncelle.
- Veri sözlüğünü güncelle.
- API dokümantasyonunu güncelle.
- Önceki modüllerle ilişkileri belgele.

Gerçekleştirilmeyen işlemleri tamamlanmış olarak işaretleme.

## 48. Gereksinim izlenebilirliği

Yeni gereksinimler için mevcut proje standardına uygun benzersiz gereksinim kimlikleri oluştur.

Her gereksinimi aşağıdaki bilgilerle ilişkilendir:

- Gereksinim kimliği.
- Gereksinim açıklaması.
- Kaynak PDD.
- İlgili iş kuralı.
- Backend bileşeni.
- Frontend bileşeni.
- Veritabanı ilişkisi.
- Test senaryosu.
- Gerçekleşme durumu.

Mevcut gereksinim kimliklerini değiştirme.

PDD-018 ile PDD-011, PDD-012, PDD-013, PDD-014 ve PDD-017 arasındaki bağımlılıkları göster.

## 49. Süreç yönetimi ve çalışma ortamı

Geliştirme sırasında aşağıdaki kurallara kesinlikle uy:

- Android emülatörünü otomatik başlatma.
- Emülatöre otomatik giriş yapma.
- Otomatik klavye veya dokunma işlemi gerçekleştirme.
- Appium veya Selenium ile cihaz kontrolü yapma.
- Kullanıcının açık süreçlerini kapatma.
- Ana PostgreSQL servisini yeniden başlatma.
- CRM projesine müdahale etme.
- CRM veritabanını değiştirme.
- Otomatik Git commit veya push yapma.

Backend ve Flutter otomatik testleri çalıştırılabilir.

Başlattığın geçici süreçlerin PID bilgilerini takip et.

İşlem öncesinde ve sonrasında 8082 portunu kontrol et.

Başlattığın geçici Maven, Java, Flutter ve izole test süreçlerini işlem sonunda kapat.

Kullanıcıya ait mevcut süreçlere müdahale etme.

## 50. Kapsam dışı işlemler

Bu PDD kapsamında aşağıdaki modülleri geliştirme:

- Müşteri İmzası ekranı.
- Yönetici Onay ekranı.
- Ayrı kapsamlı PDF rapor üretim modülü.
- PDF paylaşma ve yazdırma modülü.
- Web CRM entegrasyonu.
- Gerçek push bildirimleri.
- Takvim ekranı.
- Müşteri yönetimi ekranı.
- Finansal işlemler.
- Faturalandırma.
- Yeni görev atama sistemi.
- Offline senkronizasyon altyapısı.

Bu modüller için gerekli mevcut bağlantı noktalarını koru ancak tamamlanmış gibi gösterme.

## 51. Geliştirme öncesi zorunlu teknik değerlendirme

Prompt arşivleme işlemini tamamladıktan sonra mevcut sistemi incele.

Kodlamaya başlamadan önce aşağıdaki konuları kullanıcıya sun:

1. Rapor taslağı için önerilen veritabanı modeli.
2. Yeni Flyway migration gereksinimi.
3. Mevcut teknik değerlendirme alanlarının raporla eşleştirilmesi.
4. Takip işlemi alanlarının tekrar oluşturmadan yönetilmesi.
5. Rapor numarası üretim yöntemi.
6. Rapor sürümü ve teknisyen beyanı geçersizleşme kuralları.
7. Müşteri imzası modülü geliştirilene kadar mevcut onaya gönderim akışının nasıl korunacağı.
8. Rapor ekranının PDD-017-R01 Görevi Bitir düğmesiyle bütünleştirilmesi.
9. Yönetici ve saha personeli yetki matrisi.
10. Rapor ön izleme yaklaşımı.
11. Yeni bağımlılık gereksinimleri.
12. Geçmiş onay gönderimlerinin değişmez rapor içeriğinin korunması.
13. Eski görevlerin ve mevcut onay bekleyen görevlerin yeni rapor yapısıyla uyumluluğu.
14. Zorunlu rapor alanları ve hazırlık yüzdesinin hesaplanması.

Bu konularda kullanıcı onayı almadan şema değişikliği veya iş kuralı değişikliği gerçekleştirme.

Kullanıcı kararlarını aşağıdaki dosyaya eksiksiz arşivle:

`prompts/Modules/Reports/018-A-decisions.md`

## 52. Geliştirme sonrası doğrulama

Kullanıcı teknik kararları onayladıktan sonra geliştirmeyi gerçekleştir.

Aşağıdaki doğrulamaları çalıştır:

- Maven verify.
- Backend unit testleri.
- Backend entegrasyon testleri.
- Flutter test.
- Flutter analyze.
- Gerekliyse Android derleme doğrulaması.
- Flyway migration doğrulaması.
- Git diff kontrolü.
- Prompt SHA-256 doğrulaması.

Mevcut testlerin tamamını regresyon kapsamında çalıştır.

Başarısız testleri, uygulanamayan testleri ve ortam kısıtlamalarını açıkça raporla.

Test yapılmadığı halde başarılı olarak gösterme.

## 53. Nihai sonuç raporu

Geliştirme sonunda aşağıdaki başlıklarla ayrıntılı rapor sun:

1. Prompt arşivleme sonucu.
2. Mevcut sistem analizi.
3. Onaylanan teknik kararlar.
4. Frontend geliştirmeleri.
5. Backend geliştirmeleri.
6. Veritabanı değişiklikleri.
7. API sözleşmesi.
8. Görev tamamlama entegrasyonu.
9. Sayaç yönetimi doğrulaması.
10. Yetkilendirme ve güvenlik.
11. Rapor hazırlık ve doğrulama kuralları.
12. Oluşturulan dosyalar.
13. Değiştirilen dosyalar.
14. Otomatik test sonuçları.
15. Regresyon test sonuçları.
16. Manuel kabul adımları.
17. Bilinen eksiklikler.
18. Gelecek modüllerle bağlantı noktaları.
19. Dokümantasyon sonuçları.
20. SHA-256 eşleşmesi.
21. Geçici süreçlerin kapatılması.
22. 8082 portunun başlangıç ve bitiş durumu.
23. CRM ve Git müdahalesi yapılmadığının doğrulanması.

## 54. Nihai kabul kriteri

PDD-018 aşağıdaki koşullar sağlandığında geliştirme açısından tamamlanmış kabul edilecektir:

- Stitch görseline uygun işlevsel rapor ekranı oluşturulmuş olmalıdır.
- Bakım, arıza ve servis görevleri ortak ekranı kullanmalıdır.
- Bütün rapor bilgileri gerçek backend verilerinden alınmalıdır.
- Taslak kayıtları kalıcı olmalıdır.
- Teknik güvenlik kuralları korunmalıdır.
- Önceki modüllerin işlevleri bozulmamalıdır.
- Görevi Bitir ve Onaya Gönder işlemleri çalışmaya devam etmelidir.
- Sayaç yönetimi doğru çalışmalıdır.
- Rapor doğrulaması backend tarafından yapılmalıdır.
- Organizasyon izolasyonu korunmalıdır.
- Geçmiş onay kayıtları değişmemelidir.
- Sahte imza, onay veya CRM aktarımı oluşturulmamalıdır.
- PDD promptu eksiksiz arşivlenmiş olmalıdır.
- Test ve dokümantasyon sonuçları gerçek durumu yansıtmalıdır.

Manuel cihaz kabulü kullanıcı tarafından gerçekleştirilecektir.

**Öncelikle bu promptu eksiksiz arşivle, mevcut sistemi incele ve 51. maddede belirtilen teknik kararları kullanıcı onayına sun. Onay alınmadan geliştirmeye başlama.**