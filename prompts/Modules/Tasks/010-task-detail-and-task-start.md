# PDD-010 – ELEVORA Mobile Görev Detayı Ekranı ve Görev Başlatma Modülünün Geliştirilmesi

## 1. Proje bağlamı

Proje adı: ELEVORA Mobile – Asansör Bakım ve Teknik Servis Yönetimi

Proje dizini: `C:\Mobil\ELEVORA Mobile`

Teknolojik altyapı:

- Flutter ve Dart
- Java 17
- Spring Boot
- PostgreSQL
- Flyway
- REST API
- JWT tabanlı kimlik doğrulama

Mevcut projede aşağıdaki geliştirmeler gerçekleştirilmiştir:

- Katmanlı proje mimarisi.
- Gereksinim analizi.
- Veritabanı tasarımı ve kurulumu.
- Bağımsız mobil kimlik doğrulama.
- Flutter giriş ekranı.
- Saha personeli ana sayfası.
- Ortak üst uygulama çubuğu.
- Sabit alt navigasyon.
- Görevlerim ekranı.
- Görev arama, filtreleme, sıralama ve sayfalama.
- Rol tabanlı erişim.
- Şirket bazlı veri izolasyonu.
- Giriş ve oturum başlatma davranışının düzeltilmesi.

Bu aşamada saha personelinin kendisine atanmış görevlerin ayrıntılarını görüntüleyebileceği ve görev gerçekleştirme sürecini başlatabileceği Görev Detayı ekranı geliştirilecektir.

Ekran yalnızca görsel bir prototip olmayacaktır. Mevcut bağımsız mobil backend ve PostgreSQL veritabanıyla çalışacaktır.

## 2. PDD çalışma kuralları

Geliştirmeye başlamadan önce:

- AGENTS.md dosyasını oku.
- Mevcut PDD belgelerini incele.
- PDD-008 ana sayfa geliştirmesini incele.
- PDD-009 Görevlerim modülünü incele.
- Son gerçekleştirilen giriş ve oturum revizyonunu incele.
- Mevcut veritabanı şemasını ve görev ilişkilerini incele.
- Görev durumlarını ve izin verilen durum geçişlerini incele.
- Mevcut görev işlem geçmişi yapısını incele.
- Mevcut API sözleşmelerini incele.
- Flutter navigasyon ve ortak bileşen altyapısını incele.
- Mevcut testleri ve izlenebilirlik matrisini incele.

Bu geliştirme promptunu hiçbir özetleme, kısaltma veya yeniden yazma yapmadan aşağıdaki dosyaya kaydet:

`prompts/Modules/Tasks/010-task-detail-and-task-start.md`

PDD prompt indeksini güncelle.

Sana ayrıca Stitch ile oluşturduğum Görev Detayı ekranının tasarım görselini verdim. Bu görseli temel görsel referans olarak kullan.

Stitch tasarım promptunu ve tasarım görselini bu aşamada PDD arşivine ekleme. Bunlar proje sonunda ayrı bir çalışma kapsamında arşivlenecektir.

Geliştirme sırasında ortaya çıkan yeni iş kurallarını, kullanıcı onaylarını ve mimari kararları ilgili PDD belgelerine kaydet.

Mevcut gereksinimlerle çelişen önemli bir karar alınması gerekiyorsa geliştirmeye devam etmeden önce kullanıcı onayını al.

## 3. Geliştirme kapsamı

Bu aşamada aşağıdaki işlevleri geliştir:

- Görev Detayı ekranı.
- Dinamik görev bilgilerinin görüntülenmesi.
- Görev durum ve öncelik bilgileri.
- Görev ilerleme göstergesi.
- Görev açıklaması.
- Planlama bilgileri.
- Müşteri bilgileri.
- Asansör bilgileri.
- Adres ve konum bilgileri.
- Müşteriyi arama.
- Harita uygulamasına yönlendirme.
- Görev kapsamında yapılacak işlemler.
- Yönetici notları.
- Mevcut ek belge ve fotoğrafların görüntülenmesi.
- Görev işlem geçmişi.
- Görev durumuna göre dinamik işlem butonu.
- Görev başlatma onay penceresi.
- Backend üzerinden gerçek görev başlatma işlemi.
- Görev durum geçişlerinin doğrulanması.
- Ana sayfa ve Görevlerim ekranıyla veri senkronizasyonu.
- Görev türüne göre sonraki ekranlara yönlendirme altyapısı.
- Rol tabanlı erişim ve şirket izolasyonu.
- Yükleniyor, hata ve boş veri durumları.
- Otomatik testler.
- PDD dokümantasyonu.

Bu aşamada aşağıdaki ekranların kapsamlı geliştirmesine başlama:

- Bakım İşlemi.
- Arıza ve Servis İşlemi.
- Bakım Kontrol Listesi.
- Fotoğraf Ekleme.
- Malzeme Ekleme.
- Müşteri İmzası.
- Rapor Oluşturma.
- Yönetici Onay İşlemleri.
- Müşteri Detayı.
- Asansör Detayı.

Bu ekranlar sonraki PDD aşamalarında geliştirilecektir.

## 4. Görsel referans ve tasarım bütünlüğü

Verilen Stitch tasarım görselini temel referans olarak kullan.

Görseldeki aşağıdaki özellikleri mümkün olduğunca koru:

- Genel ekran yerleşimi.
- Görev özet kartı.
- İlerleme göstergesi.
- Bilgi kartlarının düzeni.
- Durum ve öncelik etiketleri.
- İkonlar.
- Tipografi.
- Görev geçmişi zaman çizelgesi.
- Sabit görev işlem butonu.
- Sabit alt navigasyon çubuğu.

Ancak görseldeki bütün bileşenleri körü körüne kopyalama.

Görselde eksik bırakılmış işlevleri bu prompttaki gereksinimlere göre tamamla.

Gereksiz tekrarları, okunabilirliği azaltan yerleşimleri ve mevcut tasarım sistemiyle çelişen bileşenleri düzelt.

Görev Detayı ekranı mevcut Görevlerim ekranının doğal devamı gibi görünmelidir.

Stitch görselini tek bir resim olarak uygulamaya yerleştirme.

Bütün bileşenleri gerçek Flutter widget'larıyla geliştir.

Görsel referanstan yapılan önemli değişiklikleri sonuç raporunda gerekçeleriyle belirt.

## 5. Kurumsal tasarım standartları

Mevcut ELEVORA Mobile renk paletini koru.

| Kullanım | Renk |
|---|---|
| Ana kurumsal renk | #102D4F |
| İkincil kurumsal renk | #008F91 |
| Ana arka plan | #F5F7FA |
| Kart arka planı | #FFFFFF |
| Ana metin | #102D4F |
| İkincil metin | #64748B |
| Kenarlık | #E2E8F0 |
| Başarı | #16A34A |
| Uyarı | #D97706 |
| Kritik durum | #DC2626 |
| Bilgilendirme | #2563EB |

Mevcut tema altyapısını yeniden kullan.

Mevcut ELEVORA logosunu değiştirme.

Yeni bir tasarım sistemi oluşturma.

Bütün kullanıcı arayüzü metinleri Türkçe olmalıdır.

390 × 844 mantıksal piksel referans boyutunu dikkate al ancak sabit ekran boyutuna bağımlı yerleşim oluşturma.

Farklı Android ve iOS ekran boyutlarına uyumlu bir yapı geliştir.

Dokunulabilir alanların en az 48 × 48 mantıksal piksel olmasını sağla.

## 6. Genel ekran yerleşimi

Görev Detayı ekranı aşağıdaki bölümlerden oluşmalıdır:

1. Sabit üst uygulama çubuğu.
2. Görev özet kartı.
3. Görev ilerleme alanı.
4. Görev açıklaması.
5. Yönetici notları.
6. Planlama bilgileri.
7. Müşteri bilgileri.
8. Asansör bilgileri.
9. Adres ve konum bilgileri.
10. Yapılacak işlemler.
11. Ek belgeler ve fotoğraflar.
12. Görev işlem geçmişi.
13. Sabit görev işlem alanı.
14. Mevcut sabit alt navigasyon çubuğu.

Görev ilerlemesi, yönetici notları ve ek belgeler gibi koşullu bölümler yalnızca ilgili veri bulunduğunda gösterilebilir.

Ana içerik dikey olarak kaydırılabilir olmalıdır.

Üst uygulama çubuğu, görev işlem alanı ve alt navigasyon çubuğu sabit kalmalıdır.

Bütün içerikleri tek ekrana sığdırmak için metinleri veya kartları küçültme.

Son içerik kartının sabit işlem butonunun altında kalmasını engelle.

Masaüstü tablo görünümü veya yan menü oluşturma.

## 7. Üst uygulama çubuğu

Mevcut ortak AppBar altyapısını incele ve detay ekranı kullanımını destekleyecek şekilde yeniden kullan.

Üst uygulama çubuğunda:

- Sol tarafta geri dönüş oku.
- Orta bölümde Görev Detayı başlığı.
- Sağ tarafta bildirim ikonu.

bulunmalıdır.

Beyaz arka plan, koyu lacivert başlık ve hafif alt kenarlık kullan.

Bildirim rozeti mevcut gerçek okunmamış bildirim sayısını göstermelidir.

Bildirim yoksa rozet gösterme.

Geri dönüş oku kullanıcıyı geldiği önceki ekrana döndürmelidir.

Ana Sayfa üzerinden gelindiyse Ana Sayfa'ya, Görevlerim üzerinden gelindiyse mevcut filtreleri ve kaydırma konumu korunmuş Görevlerim ekranına dönülmelidir.

Android sistem geri tuşunun davranışı da tutarlı olmalıdır.

Hamburger menü veya gereksiz işlem menüleri ekleme.

## 8. Görev özet kartı

Ekranın üst içerik bölümünde görevin temel bilgilerini gösteren bir özet kartı oluştur.

Kartta mevcut veri modelinin desteklediği ölçüde:

- Görev türü ikonu.
- Görev başlığı.
- Görev numarası.
- Görev türü.
- Görev durumu.
- Görev önceliği.
- Atanan teknisyen.
- Gecikme bilgisi.

bulunmalıdır.

Görev başlığı büyük ve koyu lacivert olmalıdır.

Görev numarası daha küçük ve ikincil metin renginde gösterilmelidir.

Görev durumu ve önceliği birbirinden bağımsız bileşenler olmalıdır.

PDD-009 kapsamında geliştirilen ortak durum ve öncelik etiketlerini yeniden kullan.

Kritik görevlerde kırmızı, yüksek öncelikli görevlerde turuncu vurgu kullan.

Görev türüne göre uygun ikon göster.

Stitch görselindeki Vadi AVM, GRV-2026-0145, Ahmet Yılmaz ve diğer örnek değerleri Flutter ekranına sabit olarak yazma.

Bütün bilgiler seçilen görevin gerçek backend yanıtından gelmelidir.

## 9. Görev ilerleme alanı

Kontrol listesine sahip bakım görevlerinde gerçek ilerleme bilgisini göster.

Örnek görünüm:

- Görev İlerlemesi
- %60
- 10 kontrol maddesinden 6’sı tamamlandı.

Turkuaz renkli yatay ilerleme çubuğu kullan.

PDD-009 kapsamında oluşturulan kontrol listesi ilerleme hesaplama mantığını yeniden kullan.

Görevlerim ekranında gösterilen ilerleme ile Görev Detayı ekranında gösterilen ilerleme aynı olmalıdır.

İlerleme hesabı gerçek kontrol listesi maddeleri ve geçerli cevap kayıtlarına dayanmalıdır.

Mükerrer cevap kayıtları ilerlemeyi hatalı artırmamalıdır.

Toplam kontrol maddesi sayısı sıfır olduğunda sıfıra bölme hatası oluşmamalıdır.

Kontrol listesi bulunmayan görevlerde bu alanı gösterme.

Kontrol listesi henüz doldurulmamışsa sahte ilerleme yüzdesi gösterme.

Kontrol listesi doldurma işlemini bu ekranda gerçekleştirme.

## 10. Görev açıklaması

Görev Açıklaması başlıklı beyaz bir bilgi kartı oluştur.

Yönetici tarafından oluşturulan gerçek görev açıklamasını göster.

Uzun açıklamalar doğal satır aralıklarıyla okunabilir olmalıdır.

Görev açıklaması gereksiz şekilde kesilmemelidir.

Teknisyen görev açıklamasını değiştirememelidir.

Açıklama bulunmadığında uygun bir boş bilgi mesajı göster veya tasarım bütünlüğüne uygun şekilde bölümü gizle.

Sahte açıklama üretme.

## 11. Yönetici notları

Yönetici Notları başlıklı bir bilgilendirme kartı oluştur.

Açık turkuaz arka plan, koyu lacivert metin ve uygun bilgi ikonu kullan.

Yönetici tarafından gerçekten kaydedilmiş göreve ilişkin notları göster.

Not bulunmadığında kartı gizle.

Teknisyen yönetici notlarını düzenleyememeli veya silememelidir.

Görev düzeltme için iade edilmişse yönetici iade açıklamasını ayrı ve belirgin bir uyarı alanında göster.

İade açıklaması için turuncu vurgu kullan.

Mevcut veri modelinde yönetici notları veya iade açıklaması ayrı olarak desteklenmiyorsa mevcut alanları incele.

Farklı amaçlarla kullanılan alanları sessizce yönetici notu olarak yorumlama.

## 12. Planlama bilgileri

Planlama Bilgileri başlıklı ayrı bir kart oluştur.

Mevcut veri modelinin desteklediği ölçüde:

- Planlanan başlangıç tarihi.
- Planlanan başlangıç saati.
- Planlanan bitiş tarihi ve saati.
- Tahmini işlem süresi.
- Görev oluşturulma tarihi.
- Görevin atanma tarihi.
- Görevi atayan kullanıcı.
- Gerçek göreve başlama zamanı.
- Gerçek tamamlanma zamanı.
- Gerçek işlem süresi.

bilgilerini göster.

Bilgileri mobil ekrana uygun dikey satırlar halinde düzenle.

Planlanan süre ile gerçek işlem süresini birbirinden ayrı tut.

Tahmini süreyi mevcut planlanan başlangıç ve bitiş zamanlarından güvenilir şekilde hesaplamak mümkünse hesapla.

Gerçek işlem süresini ancak ilgili başlangıç ve bitiş bilgileri mevcutsa ve mevcut iş kuralları buna izin veriyorsa hesapla.

Onay bekleme süresini teknisyenin aktif çalışma süresine sessizce dahil etme.

Şirketin saat dilimini kullan.

Tarih ve saat gösterimleri Türkçe olmalıdır.

Mevcut olmayan tarih veya personel bilgilerini üretme.

## 13. Gecikme iş kuralları

PDD-009 kapsamında kabul edilen gecikme hesaplama mantığını aynen koru.

Görev durumlarına göre:

| Görev durumu | Aktif gecikme kontrolü |
|---|---|
| Açık | Yapılır |
| Atanmış | Yapılır |
| Devam eden | Yapılır |
| Sorunu süren | Yapılır |
| Düzeltme bekleyen | Yapılır |
| Onay bekleyen | Yapılmaz |
| Tamamlanan | Yapılmaz |
| Kapatılan | Yapılmaz |
| İptal edilen | Yapılmaz |

Mevcut gerçek enum değerlerini kullan.

Onay bekleyen görevlerde teknisyenin aktif gecikme etiketi gösterilmemelidir.

Teknisyenin geçmişte geç tamamladığı bir göreve ait gerçek geçmiş zaman bilgilerini silme.

Gecikme durumunu hesaplamak için yalnızca PDD-009 kapsamında kabul edilen teslim süresi kurallarını kullan.

Görev Detayı, Görevlerim ve Ana Sayfa ekranlarında farklı gecikme hesaplamaları oluşturma.

## 14. Müşteri bilgileri

Müşteri Bilgileri başlıklı beyaz bir kart oluştur.

Mevcut veri modelinin desteklediği ölçüde:

- Müşteri adı.
- Müşteri numarası.
- Müşteri türü.
- Yetkili kişi.
- Telefon numarası.
- Diğer gerekli iletişim bilgileri.

gösterilmelidir.

Kartın altında:

- Müşteriyi Ara.
- Müşteri Detayı.

işlemleri bulunmalıdır.

Müşteriyi Ara işlemi geçerli telefon numarası bulunduğunda telefonun arama uygulamasını açmalıdır.

Doğrudan otomatik telefon araması başlatma. Kullanıcının telefon uygulaması üzerinden aramayı kendisinin onaylamasını sağla.

Telefon numarası bulunmadığında veya geçersiz olduğunda uygun bilgilendirme göster.

Gereksiz telefon arama izinleri isteme.

Müşteri Detayı işlemi gelecekte geliştirilecek Müşteri Detayı ekranının yönlendirme altyapısına bağlanmalıdır.

Ekran henüz mevcut değilse kullanıcıya açıkça geliştirme durumunu belirten geçici bir bilgilendirme sun.

Müşteri düzenleme, silme veya yeni müşteri oluşturma işlemleri ekleme.

CRM entegrasyonu henüz yapılmadığından mevcut mobil görev kayıtlarının desteklediği müşteri bilgilerini kullan.

Eksik müşteri alanlarını doldurmak için CRM veritabanına bağlanma.

## 15. Asansör bilgileri

Asansör Bilgileri başlıklı ayrı bir kart oluştur.

Mevcut veri modelinin desteklediği ölçüde:

- Asansör adı.
- Asansör numarası.
- Asansör türü.
- Marka.
- Kapasite.
- Durak sayısı.
- Son bakım tarihi.
- Mevcut durum.

bilgilerini göster.

Aktiflik durumu gerçek veri bulunduğunda uygun bir etiketle gösterilmelidir.

Görevin durumuyla asansörün çalışma durumunu birbirine karıştırma.

Kartın altında Asansör Detayını Görüntüle bağlantısı bulunmalıdır.

Bu bağlantı gelecekte oluşturulacak Asansör Detayı ekranına yönlendirme altyapısı sağlamalıdır.

Ekran henüz geliştirilmediyse geçici ve açık bir bilgilendirme göster.

Asansör bilgileri teknisyen tarafından düzenlenememelidir.

Asansör silme veya yeni asansör ekleme işlemleri oluşturma.

Asansörler için ayrı bir alt navigasyon sekmesi oluşturma.

Mevcut mobil veri modelinde bulunmayan teknik asansör bilgilerini sabit olarak yazma.

## 16. Adres ve konum bilgileri

Adres ve Konum başlıklı bir kart oluştur.

Görevle ilişkili gerçek adresi göster.

Adresin yanında konum pini ikonu kullan.

Stitch görselindeki küçük harita ön izleme alanını tasarım referansı olarak değerlendir.

Bu aşamada Google Maps SDK veya ücretli harita servisi entegrasyonu gerçekleştirme.

Gerçek harita verisi bulunmuyorsa sahte bir konum işaretini gerçek harita gibi gösterme.

Bunun yerine mevcut adres bilgisiyle uyumlu sade bir konum kartı oluştur.

Kartın altında Yol Tarifi Al butonu bulunmalıdır.

Geçerli koordinatlar mevcutsa koordinatları, koordinat bulunmuyorsa gerçek adres bilgisini kullanarak telefonun desteklediği harita uygulamasına yönlendirme yap.

Mevcut Flutter bağımlılıklarını incele. Gerekli olduğunda güvenilir ve platform uyumlu bir URL açma paketi kullan.

Gereksiz konum izni isteme.

Kullanıcının anlık konumunu bu aşamada toplama.

Adres veya koordinat bulunmadığında butonu uygun şekilde devre dışı bırak veya açıklayıcı bilgilendirme göster.

Harita uygulaması açılamadığında uygulamanın çökmesini engelle.

## 17. Görev kapsamında yapılacak işlemler

Yapılacak İşlemler başlıklı bir kart oluştur.

Bu alan görevin gerçekleştirilmesi sırasında tamamlanması gereken temel işlem adımlarını özetlemelidir.

Periyodik bakım görevlerinde mevcut iş kurallarına uygun olarak:

- Bakım kontrol listesinin doldurulması.
- Mekanik ve elektriksel bileşenlerin kontrol edilmesi.
- Güvenlik kontrollerinin gerçekleştirilmesi.
- Gerekli bakım fotoğraflarının eklenmesi.
- Kullanılan malzemelerin kaydedilmesi.
- İşlem açıklamalarının yazılması.
- Gerekli müşteri imzasının alınması.
- İşlemin yönetici onayına gönderilmesi.

gibi adımlar gösterilebilir.

Arıza ve servis görevlerinde görev türüne uygun işlem kapsamı gösterilmelidir.

Bakım görevlerine özgü adımları bütün görev türlerinde aynı şekilde gösterme.

Mevcut iş kurallarında zorunluluğu belirlenmemiş fotoğraf, malzeme veya imza işlemlerini kendiliğinden zorunlu hale getirme.

Gerçek görev kapsamı veya yapılandırılmış kontrol listesi mevcutsa öncelikle bu verileri kullan.

Bu alan yalnızca bilgilendirme amacı taşımalıdır.

Görev Detayı ekranını kapsamlı bir veri giriş formuna dönüştürme.

## 18. Ek belgeler ve fotoğraflar

Ek Belgeler ve Fotoğraflar başlıklı bir kart oluştur.

Bu bölümde göreve gerçekten bağlı olan ve teknisyenin erişim yetkisi bulunan dosyaları göster.

Mevcut veri modelinin desteklediği ölçüde:

- Dosya adı.
- Dosya türü.
- Dosya boyutu.
- Fotoğraf ön izlemesi.
- Görüntüleme işlemi.

bulunmalıdır.

PDF dosyaları için belge ikonu, görseller için fotoğraf ikonu veya güvenli ön izleme kullan.

Dosya erişimlerinde backend yetkilendirmesini koru.

Başka şirkete veya başka personele ait dosyalar görüntülenememelidir.

Yetkisiz herkese açık dosya URL'leri oluşturma.

Mevcut saha fotoğrafları ile yönetici tarafından göreve eklenen referans belgelerini birbirine karıştırma.

Mevcut veri modelinde referans belge yönetimi bulunmuyorsa yeni bir dosya yönetim sistemi oluşturma.

Sahte PDF veya fotoğraf kayıtları gösterme.

İşlevin mevcut altyapı tarafından desteklenmeyen kısmını sonuç raporunda belirt.

Yeni fotoğraf yükleme, belge yükleme veya silme işlemleri bu aşamada geliştirilmemelidir.

## 19. Görev işlem geçmişi

Görev Geçmişi başlıklı bir zaman çizelgesi oluştur.

Mevcut `gorev_islem_gecmisi` tablosundaki gerçek kayıtları kullan.

En yeni işlem en üstte gösterilmelidir.

Her geçmiş kaydında mevcut veri modelinin desteklediği ölçüde:

- İşlem türü.
- İşlem tarihi.
- İşlem saati.
- İşlemi gerçekleştiren kullanıcı.
- Önceki görev durumu.
- Yeni görev durumu.
- İşlem açıklaması.

bulunmalıdır.

Örnek işlem türleri:

- Görev Oluşturuldu.
- Görev Atandı.
- Görev Başlatıldı.
- Görev Güncellendi.
- Yönetici Onayına Gönderildi.
- Düzeltme İçin İade Edildi.
- Görev Onaylandı.
- Görev Tamamlandı.
- Görev İptal Edildi.

Mevcut veri modelinde bulunmayan işlem türlerini doğrudan yeni enum değerleri olarak ekleme.

Stitch görselinde yer alan Görev Görüntülendi kaydını mevcut iş kurallarında böyle bir kayıt zorunluluğu bulunmuyorsa her ekran açılışında oluşturma.

Salt okunur görev detayı sorgusu gereksiz işlem geçmişi kayıtları üretmemelidir.

Zaman çizelgesinde dairesel ikonlar ve ince bağlantı çizgileri kullan.

Geçmiş kayıtları düzenlenemez ve silinemez olmalıdır.

Çok fazla geçmiş kaydı bulunduğunda bütün kayıtları sınırsız şekilde yüklemek yerine mevcut API standartlarına uygun sayfalama veya Daha Fazla Göster mekanizması kullan.

## 20. Görev durumuna göre ana işlem butonu

Görev Detayı ekranındaki ana işlem butonu görev durumuna göre dinamik olarak değişmelidir.

Mevcut görev durumları ve durum geçişleriyle uyumlu aşağıdaki davranışları uygula:

| Görev durumu | Ana işlem |
|---|---|
| Açık veya atanmış | Görevi Başlat, yalnızca başlatmaya yetkiliyse |
| Devam eden | Göreve Devam Et |
| Sorunu süren | Müdahaleye Devam Et |
| Onay bekleyen | Gönderilen Raporu Görüntüle |
| Düzeltme bekleyen | Düzeltmeleri Yap |
| Tamamlanan | Tamamlanan İşlemi Görüntüle |
| Kapatılan | İşlem Kayıtlarını Görüntüle |
| İptal edilen | Aktif işlem butonu gösterilmez |

Tablodaki durumları mevcut gerçek enum değerleriyle eşleştir.

Görevin atanmış olması, kullanıcının görevi başlatma yetkisine sahip olması ve mevcut durum geçişinin izinli olması backend tarafından doğrulanmalıdır.

Açık durumdaki görevlerin başlatılabilirliği mevcut iş kurallarında tanımlanmamışsa kullanıcı onayı al.

Onay bekleyen görevlerde düzenleme işlemlerine izin verme.

Tamamlanan, kapatılan ve iptal edilen görevlerin tekrar başlatılmasına izin verme.

Düzeltme bekleyen görevlerde gerçek yönetici iade açıklamasını göster.

Bu aşamada düzeltme formunun tamamını geliştirme.

Görev raporu veya işlem ekranı henüz mevcut değilse butonların davranışı kullanıcıya açık olmalıdır. Henüz gerçekleştirilemeyen bir işlemi tamamlanmış gibi gösterme.

## 21. Sabit görev işlem alanı

Ekranın alt bölümünde, mevcut sabit alt navigasyon çubuğunun hemen üzerinde bir görev işlem alanı oluştur.

Alan özellikleri:

- Beyaz arka plan.
- Hafif üst kenarlık.
- 16 piksel yatay boşluk.
- Dengeli dikey boşluk.
- Tam genişlikte ana işlem butonu.

Ana buton özellikleri:

- Koyu lacivert arka plan.
- Beyaz metin.
- Yaklaşık 54–56 piksel yükseklik.
- 12 piksel köşe yuvarlaklığı.
- Görev durumuna uygun ikon.

Görev işlem alanı kaydırma sırasında sabit kalmalıdır.

İşlem devam ederken butonda yükleniyor göstergesi bulunmalıdır.

Aynı işlem tamamlanmadan butona tekrar basılması engellenmelidir.

İptal edilmiş görevlerde gereksiz boş bir işlem alanı bırakma.

## 22. Görev başlatma onay penceresi

Başlatılabilir durumdaki bir görev için Görevi Başlat butonuna dokunulduğunda onay penceresi aç.

Pencere başlığı:

“Görevi Başlat”

Açıklama:

“Bu görevi başlatmak istediğinizden emin misiniz? Göreve başlama zamanınız sistem tarafından kaydedilecektir.”

Butonlar:

- Vazgeç.
- Görevi Başlat.

Vazgeç işlemi hiçbir backend durum değişikliğine neden olmamalıdır.

Onay işlemi gerçek görev başlatma API isteğini göndermelidir.

Görev başlatma isteği başarılı olmadan Flutter tarafında görevi başlamış olarak işaretleme.

İşlem başarısız olursa mevcut görev durumu korunmalı ve anlaşılır hata mesajı gösterilmelidir.

## 23. Gerçek görev başlatma işlemi

Görev başlatma işlemini backend üzerinden gerçekleştir.

Öncelikle mevcut görev durum geçişlerini ve ilgili veritabanı kısıtlarını incele.

Görev başlatılırken:

1. Geçerli JWT doğrulanmalıdır.
2. Kullanıcının aktifliği doğrulanmalıdır.
3. Şirketin aktifliği doğrulanmalıdır.
4. Kullanıcının rolü doğrulanmalıdır.
5. Görevin ilgili şirkete ait olduğu doğrulanmalıdır.
6. Görevin giriş yapan personele atanmış olduğu doğrulanmalıdır.
7. Görevin mevcut durumunun başlatmaya uygun olduğu doğrulanmalıdır.
8. Gerçek başlama zamanı backend tarafından oluşturulmalıdır.
9. Görev durumu izin verilen devam eden durumuna geçirilmelidir.
10. Görev işlem geçmişi kaydı oluşturulmalıdır.
11. Güncel görev bilgileri istemciye döndürülmelidir.

Göreve başlama zamanını Flutter istemcisinden gelen tarih bilgisine göre belirleme.

Görev durumunun güncellenmesi, başlama zamanının kaydedilmesi ve işlem geçmişi oluşturulması tek bir veritabanı transaction'ı içerisinde gerçekleştirilmelidir.

İşlem geçmişi oluşturulamazsa görev durumu değişikliği de geri alınmalıdır.

Görev başlatılırken önceki gerçek başlangıç zamanını gereksiz şekilde değiştirme.

Görev zaten başlatılmışsa yeni bir başlatma geçmişi oluşturma.

Eş zamanlı isteklerde görevin birden fazla kez başlatılmasını önle.

Mevcut mimariye uygun optimistic locking, koşullu güncelleme veya transaction tabanlı güvenli bir yaklaşım kullan.

Teknisyenin başka bir aktif görevi bulunması nedeniyle yeni göreve başlayıp başlayamayacağı mevcut iş kurallarında tanımlanmamışsa kendi kararınla kısıtlama ekleme. Kullanıcı onayı al.

Planlanan başlangıç zamanından önce veya sonra görev başlatma konusunda mevcut iş kurallarını koru.

Yeni bir zaman kısıtlaması gerekiyorsa kullanıcı onayı al.

Görev başlatma sırasında bakım formu, arıza formu veya kontrol listesi kayıtlarının otomatik oluşturulması mevcut gereksinimlerde açıkça tanımlanmamışsa bu işlemleri sonraki modüllere bırak.

## 24. Görev türüne göre yönlendirme

Görev Detayı ekranı bütün görev türleri için ortak olmalıdır.

Görev türüne göre aşağıdaki yönlendirme altyapısını hazırla:

- Periyodik Bakım → Bakım İşlemi.
- Arıza Müdahalesi → Arıza ve Servis İşlemi.
- Servis Kontrolü → Arıza ve Servis İşlemi.

Mevcut veri modelinde başka görev türleri varsa ilgili türleri incele.

Görev kimliğini yönlendirme parametresi olarak taşı.

Görev başlatma başarılı olduğunda güncel görev durumunu göster.

İlgili işlem ekranı henüz geliştirilmediği için kullanıcıya açık bir geçici bilgilendirme sun veya mevcut route altyapısına uygun geçici ekran kullan.

Henüz geliştirilmemiş bir bakım veya arıza formunu çalışıyormuş gibi gösterme.

Kullanıcı Görev Detayı ekranına döndüğünde güncel görev durumunu görüntüleyebilmelidir.

Her görev türü için tamamen farklı bir Görev Detayı ekranı oluşturma.

## 25. Ana Sayfa ve Görevlerim entegrasyonu

PDD-008 ve PDD-009 kapsamında oluşturulan görev kartlarının yönlendirmelerini gerçek Görev Detayı ekranına bağla.

Aşağıdaki geçişler çalışmalıdır:

- Ana Sayfa → Acil ve Öncelikli Görevler → Görev Detayı.
- Ana Sayfa → Bugünkü Görevler → Görev Detayı.
- Ana Sayfa → Görevle ilişkili diğer kartlar → Görev Detayı.
- Görevlerim → Görev Kartı → Görev Detayı.

Görev detayına seçilen gerçek görev kimliğiyle geçilmelidir.

Yalnızca önceki ekranda bulunan kart verilerini kullanarak bütün görev detayını oluşturma.

Görev Detayı ekranı güncel bilgileri backend üzerinden yüklemelidir.

Görev başlatıldıktan sonra:

- Görev Detayı ekranındaki durum güncellenmelidir.
- Ana işlem butonu güncellenmelidir.
- Görev işlem geçmişi güncellenmelidir.
- Görevlerim ekranındaki ilgili görev kartı güncellenmelidir.
- Görev durum filtrelerinin sayaçları güncellenmelidir.
- Ana Sayfa günlük özet istatistikleri güncellenmelidir.
- Öncelikli görev listeleri mevcut kurallara göre güncellenmelidir.

Kullanıcının mevcut arama, filtreleme, sıralama ve kaydırma tercihlerini mümkün olduğu ölçüde koru.

Görev durum değişikliği nedeniyle seçili filtreye artık uymuyorsa görev ilgili listeden çıkarılmalıdır.

Eski görev verilerinin güncel backend durumunu ezmesini engelle.

## 26. Sabit alt navigasyon

Mevcut ortak navigasyon kabuğunu yeniden kullan.

Sekmeler:

1. Ana Sayfa.
2. Görevler.
3. Takvim.
4. Müşteriler.
5. Ayarlar.

Görev Detayı ekranında Görevler sekmesini aktif göster.

Ana Sayfa üzerinden açılan görevlerde de önceki ekran bilgisini koru.

Geri dönüş işlemi kullanıcıyı doğru kaynak ekrana döndürmelidir.

Mevcut navigasyon çubuğunun:

- Yüksekliğini.
- Renklerini.
- İkonlarını.
- Yazı boyutlarını.
- Sekme sıralamasını.

değiştirme.

Görev Detayı ekranı için ikinci bir alt navigasyon oluşturma.

Detay ekranı açıkken diğer alt navigasyon sekmelerine geçiş mevcut navigasyon mimarisiyle uyumlu çalışmalıdır.

Görev başlatma işlemi sürerken ekran geçişi nedeniyle tutarsız durum oluşmasını engelle.

## 27. Backend API geliştirmesi

Mevcut katmanlı backend mimarisini koru.

Görev Detayı ve görev başlatma için mevcut endpointleri incele.

Uygun endpoint bulunmuyorsa mevcut API standartlarına uyumlu endpointler oluştur.

Önerilen endpointler:

`GET /api/tasks/{taskId}`

`POST /api/tasks/{taskId}/start`

Gerekli olduğunda görev geçmişi için ayrı bir sayfalı endpoint oluştur:

`GET /api/tasks/{taskId}/history`

Endpoint isimlerini mevcut PDD-009 API sözleşmesine uygun şekilde kesinleştir.

Görev Detayı yanıtı mevcut veri modelinin desteklediği ölçüde:

- Görev kimliği.
- Görev numarası.
- Görev başlığı.
- Görev türü.
- Görev durumu.
- Öncelik.
- Açıklama.
- Atanan teknisyen.
- Planlama bilgileri.
- Gerçek işlem zamanları.
- Müşteri bilgileri.
- Asansör bilgileri.
- Adres ve koordinatlar.
- Kontrol listesi ilerlemesi.
- Gecikme bilgisi.
- Yönetici notları.
- İade açıklaması.
- Görev kapsamı.
- Yetkili ek dosyalar.
- Görev işlem geçmişi.
- İzin verilen kullanıcı işlemleri.

bilgilerini sağlamalıdır.

Entity nesnelerini doğrudan API yanıtı olarak döndürme.

DTO ve mapper katmanlarını kullan.

İzin verilen görev işlemlerini mümkün olduğu ölçüde merkezi backend iş kurallarından türet.

Flutter tarafındaki buton görünürlüğünü tek güvenlik kontrolü olarak kullanma.

Görev başlatma endpointinde istemcinin kullanıcı kimliği, şirket kimliği, hedef durum veya başlama zamanı belirlemesine izin verme.

Mevcut API hata sözleşmesini koru.

Geçersiz durum geçişlerini uygun hata yanıtlarıyla yönet.

Yetkisiz görev erişiminde görev varlığını veya başka şirkete ait bilgileri gereksiz şekilde ifşa etme.

## 28. Flutter veri erişim mimarisi

Mevcut Flutter katmanlı mimarisini koru.

PDD-009 kapsamında oluşturulan görev modülünü incele ve uygun şekilde genişlet.

Gerekli:

- Görev detay modeli.
- Görev işlem geçmişi modeli.
- Planlama bilgi modeli.
- Müşteri ve asansör bilgi modelleri.
- Görev başlatma yanıt modeli.
- Service metotları.
- Repository metotları.
- Provider veya mevcut durum yönetimi sınıfları.
- Görev Detayı ekranı.
- Ortak kart bileşenleri.

oluşturulmalı veya mevcut yapılar yeniden kullanılmalıdır.

UI içerisinde doğrudan HTTP isteği gerçekleştirme.

Mevcut token yenileme, hata yönetimi ve kimlik doğrulama altyapısını kullan.

Gereksiz yeni state management paketleri ekleme.

Görev listeleme ve görev detayında aynı veriler için birbirinden kopuk, tutarsız durum yönetimi oluşturma.

Asenkron işlemler tamamlandığında artık kullanılmayan ekranların durumunu güncelleme.

Görev kimliği değiştiğinde önceki görevin bilgilerini yeni görev ekranında gösterme.

## 29. Rol tabanlı erişim ve güvenlik

Mevcut roller:

- COMPANY_ADMIN.
- FIELD_PERSONNEL.

Bu aşamada saha personeline ait Görev Detayı ekranını geliştir.

Şirket yöneticisinin mevcut giriş ve yönlendirme akışını bozma.

Saha personeli yalnızca kendisine atanmış ve kendi şirketine ait görevlerin ayrıntılarını görüntüleyebilmelidir.

Saha personeli:

- Yetkili görev bilgilerini görüntüleyebilir.
- Mevcut müşteri iletişim bilgilerini kullanabilir.
- Görev konumuna yol tarifi alabilir.
- Yetkili ek belgeleri görüntüleyebilir.
- Uygun durumdaki kendi görevini başlatabilir.
- Başlatılmış görevine devam edebilir.

Saha personeli aşağıdaki işlemleri yapamamalıdır:

- Görev oluşturma.
- Görev silme.
- Görev atama.
- Başka teknisyene görev devretme.
- Görev önceliğini değiştirme.
- Görev açıklamasını değiştirme.
- Planlanan tarihi yetkisiz şekilde değiştirme.
- Yönetici notlarını değiştirme.
- Görev geçmişini değiştirme.
- Yönetici onayı verme.
- Müşteri veya asansör bilgilerini düzenleme.
- Başka personele ait görevleri görüntüleme veya başlatma.
- Başka şirkete ait görevlere erişme.

Bütün yetkilendirme kontrolleri backend üzerinde gerçekleştirilmelidir.

İstemciden gelen görev kimliğini tek başına yetkilendirme için yeterli kabul etme.

Görev detayındaki ilişkili müşteri, asansör, dosya ve geçmiş sorgularında şirket izolasyonunu koru.

Parola, access token, refresh token ve hassas müşteri bilgilerini gereksiz şekilde loglama.

## 30. Veritabanı kuralları

Mevcut `elevora_mobile_db` veritabanını kullan.

Özellikle aşağıdaki tabloları ve ilişkilerini incele:

- gorevler
- gorev_islem_gecmisi
- kullanicilar
- organizasyonlar
- kontrol_listeleri
- kontrol_listesi_maddeleri
- kontrol_listesi_cevaplari
- bakim_formlari
- ariza_mudahale_formlari
- saha_notlari
- saha_fotograflari
- kullanilan_malzemeler
- musteri_imzalari
- onay_islemleri

Görev detayında kullanılacak müşteri ve asansör bilgilerinin mevcut mobil şemada nasıl temsil edildiğini incele.

Mevcut alanları ve ilişkileri yeniden kullan.

Yeni tablo oluşturmayı varsayılan çözüm olarak değerlendirme.

Mevcut V1, V2 ve V3 migration dosyalarını değiştirme.

Yeni migration gerçekten zorunluysa önce gerekçesini açıkla ve kullanıcı onayını al.

Yeni tablo veya sütun oluşturulması durumunda ERD, veri sözlüğü, gereksinim belgeleri ve izlenebilirlik matrisini güncelle.

Mevcut veri modelinin desteklemediği alanlar için sahte değer üretme.

## 31. CRM entegrasyonu yasağı

Mobil uygulama bağımsız olarak geliştirilmeye devam edecektir.

Bu aşamada CRM entegrasyonu gerçekleştirme.

Aşağıdaki kaynaklara müdahale etme:

- `C:\crm Bitirme\CRM`
- `crm_system_db`
- 8081 portundaki CRM backend.
- CRM kullanıcı hesapları.
- CRM API endpointleri.

Mevcut pasif CRM entegrasyon altyapısını silme veya etkinleştirme.

Mobil uygulama yalnızca kendi backend'i ve kendi PostgreSQL veritabanıyla çalışmalıdır.

CRM web uygulaması kapalıyken Görev Detayı ve görev başlatma işlevleri çalışabilmelidir.

## 32. Giriş ve oturum politikasının korunması

Son gerçekleştirilen giriş ve oturum revizyonunu kesinlikle bozma.

Uygulama tamamen kapatılıp yeniden başlatıldığında giriş ekranı gösterilmelidir.

Beni Hatırla seçeneği yalnızca e-posta adresini hatırlamalıdır.

Parola otomatik doldurulmamalıdır.

Otomatik hesap girişi gerçekleştirilmemelidir.

Uygulama arka plana alınıp geri açıldığında geçerli mevcut oturum korunmalıdır.

Çıkış yapıldığında önceki kullanıcıya ait görev detayları, görev listeleri ve diğer kullanıcı durumları temizlenmelidir.

Farklı hesapla giriş yapıldığında önceki kullanıcının görev bilgileri görüntülenmemelidir.

## 33. Yükleniyor, hata ve boş veri durumları

Aşağıdaki durumları destekle:

- Görev detayının ilk yüklenmesi.
- Görev detayının başarıyla yüklenmesi.
- Görevin bulunamaması.
- Göreve erişim yetkisinin bulunmaması.
- Backend bağlantı hatası.
- Sunucu hatası.
- Oturumun geçersiz olması.
- Görevin başka bir personele atanmış olması.
- Görevin görüntüleme sırasında iptal edilmesi.
- Görev başlatma işleminin devam etmesi.
- Görev başlatma işleminin başarılı olması.
- Görev başlatma işleminin başarısız olması.
- Görev durumunun başka bir işlem nedeniyle değişmiş olması.
- Müşteri iletişim bilgisinin bulunmaması.
- Adres bilgisinin bulunmaması.
- Görev geçmişinin bulunmaması.
- Ek belgelerin bulunmaması.

İlk yüklemede mevcut tasarım sistemine uygun iskelet yükleme görünümü veya yükleniyor göstergesi kullan.

Bağlantı hatasında:

“Görev bilgileri yüklenemedi.”

mesajı ve Tekrar Dene işlemi göster.

Görev başlatma isteği sırasında bağlantı kesilirse işlemin kesin olarak başarısız olduğunu varsayma.

Gerekli olduğunda görev durumunu backend üzerinden yeniden sorgula.

Aynı görevin tekrar başlatılmasına veya mükerrer geçmiş kaydı oluşmasına neden olma.

Görev detayında aşağı çekerek yenileme özelliğini destekle.

Backend hatalarını sabit örnek verilerle gizleme.

## 34. Ortak bileşenler

Mevcut ortak Flutter bileşenlerini yeniden kullan veya uygun şekilde genişlet.

Gerekli bileşenler:

- Detay ekranı AppBar.
- Görev özet kartı.
- Görev durum etiketi.
- Öncelik etiketi.
- Gecikme etiketi.
- Görev türü ikonu.
- Kontrol listesi ilerleme göstergesi.
- Ortak bilgi kartı.
- İkonlu bilgi satırı.
- Yönetici notu kartı.
- Müşteri bilgi kartı.
- Asansör bilgi kartı.
- Adres ve konum kartı.
- Yapılacak işlemler kartı.
- Ek belge bileşeni.
- Görev geçmişi zaman çizelgesi.
- Sabit görev işlem alanı.
- Görev başlatma onay penceresi.
- Yükleniyor bileşeni.
- Hata bileşeni.

Bütün ekranı tek bir büyük Dart dosyasında geliştirme.

Mevcut klasör organizasyonunu ve kod standartlarını koru.

## 35. Test ve demo verileri

PDD-008 ve PDD-009 kapsamında oluşturulan test verilerini incele.

Uygun mevcut test fixture'larını yeniden kullan.

Gerekli olduğunda izole test veritabanında aşağıdaki senaryolara uygun test verileri oluştur:

- Başlatılabilir bakım görevi.
- Başlatılabilir arıza görevi.
- Devam eden bakım görevi.
- Devam eden arıza görevi.
- Kritik öncelikli görev.
- Kontrol listesi ilerlemesi bulunan görev.
- Onay bekleyen görev.
- Düzeltme bekleyen görev.
- Tamamlanan görev.
- Kapatılan görev.
- İptal edilen görev.
- Yönetici notu bulunan görev.
- İşlem geçmişi bulunan görev.
- Eksik müşteri veya asansör bilgisi bulunan görev.
- Başka personele atanmış görev.
- Başka şirkete ait görev.

Mevcut gerçek kullanıcıların verilerini değiştirme.

Mevcut test hesaplarının parolalarını değiştirme.

Yerel geliştirme veritabanında demo veri gerekiyorsa kontrollü, açıkça çalıştırılan ve tekrar çalıştırılabilir bir yöntem kullan.

Üretim ortamında otomatik demo veri oluşturma.

Stitch görselindeki örnek bilgileri doğrudan Flutter ekranına sabit olarak yazma.

## 36. Otomatik test gereksinimleri

Backend unit ve integration testleri ile Flutter unit ve widget testleri oluştur.

En az aşağıdaki senaryoları mevcut veri modelinin desteklediği ölçüde doğrula:

| No | Test senaryosu |
|---|---|
| 1 | Saha personelinin kendi görev detayını görüntülemesi |
| 2 | Başka personele ait görevin görüntülenememesi |
| 3 | Başka şirkete ait görevin görüntülenememesi |
| 4 | Oturumsuz isteğin reddedilmesi |
| 5 | Yetkisiz rolün reddedilmesi |
| 6 | Pasif kullanıcının reddedilmesi |
| 7 | Pasif şirketin reddedilmesi |
| 8 | Bulunmayan görevin yönetilmesi |
| 9 | Gerçek görev bilgilerinin doğru döndürülmesi |
| 10 | Görev durum ve öncelik bilgilerinin doğruluğu |
| 11 | Kontrol listesi ilerlemesinin doğruluğu |
| 12 | Görevlerim ve Görev Detayı ilerleme tutarlılığı |
| 13 | Sıfır kontrol maddesi durumunun yönetilmesi |
| 14 | Planlama bilgilerinin doğruluğu |
| 15 | Şirket saat diliminin doğru kullanılması |
| 16 | Müşteri bilgilerinin yetkili şekilde döndürülmesi |
| 17 | Asansör bilgilerinin yetkili şekilde döndürülmesi |
| 18 | Eksik ilişkili verilerin güvenli yönetilmesi |
| 19 | Yönetici notlarının görüntülenmesi |
| 20 | Yönetici notu yokken kartın gizlenmesi |
| 21 | Görev geçmişinin doğru sıralanması |
| 22 | Görev geçmişinde şirket izolasyonu |
| 23 | Salt okunur sorgunun gereksiz geçmiş kaydı oluşturmaması |
| 24 | Başlatılabilir görevin başarıyla başlatılması |
| 25 | Gerçek başlangıç zamanının backend tarafından kaydedilmesi |
| 26 | Görev durumunun doğru güncellenmesi |
| 27 | Görev başlatma geçmişinin oluşturulması |
| 28 | İşlem geçmişi hatasında transaction rollback |
| 29 | Başka personelin görevinin başlatılamaması |
| 30 | Başka şirketin görevinin başlatılamaması |
| 31 | İptal edilen görevin başlatılamaması |
| 32 | Tamamlanan görevin başlatılamaması |
| 33 | Onay bekleyen görevin yeniden başlatılamaması |
| 34 | Aynı görevin mükerrer başlatılmasının engellenmesi |
| 35 | Eş zamanlı başlatma isteklerinin güvenli yönetilmesi |
| 36 | İstemciden gönderilen yetkisiz durum değişikliğinin reddedilmesi |
| 37 | Görev başlatma onay penceresinin açılması |
| 38 | Vazgeç işleminin API isteği oluşturmaması |
| 39 | İşlem sürerken tekrar tıklamanın engellenmesi |
| 40 | Başarısız başlatma işleminde mevcut durumun korunması |
| 41 | Başlatma sonrasında güncel durumun gösterilmesi |
| 42 | Duruma göre doğru işlem butonunun gösterilmesi |
| 43 | İptal edilen görevde işlem butonunun gizlenmesi |
| 44 | Onay bekleyen görevde düzenleme işlemlerinin sunulmaması |
| 45 | Onay bekleyen görevde aktif gecikme etiketi gösterilmemesi |
| 46 | Düzeltme bekleyen görevde iade açıklamasının gösterilmesi |
| 47 | Ana Sayfa üzerinden doğru görev detayına geçilmesi |
| 48 | Görevlerim üzerinden doğru görev detayına geçilmesi |
| 49 | Geri dönüşte filtrelerin korunması |
| 50 | Görev başlatma sonrasında görev listesinin güncellenmesi |
| 51 | Ana Sayfa istatistiklerinin güncellenmesi |
| 52 | Geçerli telefon numarasıyla arama yönlendirmesi |
| 53 | Eksik telefon numarasının yönetilmesi |
| 54 | Geçerli adresle harita yönlendirmesi |
| 55 | Eksik adresin yönetilmesi |
| 56 | Harita uygulaması açılamadığında hata yönetimi |
| 57 | Yükleniyor durumunun görüntülenmesi |
| 58 | Backend hata durumunun görüntülenmesi |
| 59 | Tekrar Dene işleminin çalışması |
| 60 | Aşağı çekerek yenileme |
| 61 | Farklı ekran boyutlarında taşma oluşmaması |
| 62 | Sabit alt navigasyonun korunması |
| 63 | Oturum kapatıldığında görev detayının temizlenmesi |
| 64 | CRM kapalıyken görev detayının çalışması |
| 65 | CRM kapalıyken görev başlatmanın çalışması |
| 66 | Mevcut giriş politikasının korunması |
| 67 | Mevcut Ana Sayfa ve Görevlerim işlevlerinin bozulmaması |

Ek dosya altyapısı mevcutsa dosya erişim yetkilendirmesine ilişkin testleri de oluştur.

Telefon ve harita uygulaması yönlendirmelerini Flutter testlerinde uygun mock veya test double kullanarak doğrula.

Gerçek telefon veya harita uygulamasını otomatik olarak açma.

Mevcut veri modelinin desteklemediği senaryoları başarılı olarak raporlama.

Uygulanamayan testleri gerekçeleriyle belgele.

Mevcut backend ve Flutter testlerini yeniden çalıştır.

Flutter analyze kontrolünü gerçekleştir.

Testleri geçirebilmek için güvenlik kontrollerini kaldırma veya iş kurallarını gevşetme.

## 37. Emülatör ve bilgisayar kaynaklarının kullanımı

AGENTS.md dosyasındaki mevcut çalışma kurallarına kesinlikle uy.

Bu aşamada:

- Emülatör üzerinde otomatik kullanıcı etkileşimi gerçekleştirme.
- ADB ile otomatik e-posta veya parola girme.
- Otomatik tıklama gerçekleştirme.
- Otomatik ekran kaydırma gerçekleştirme.
- Emülatör gerektiren otomatik entegrasyon testleri çalıştırma.
- Görsel doğrulama için tekrar tekrar APK oluşturma veya yükleme.
- Geliştiricinin açık bıraktığı Android emülatörünü kapatma.

Backend unit ve integration testlerini çalıştır.

Flutter unit ve widget testlerini çalıştır.

Flutter analyze kontrolünü gerçekleştir.

Emülatör üzerindeki gerçek görsel ve işlevsel doğrulamayı geliştirici olarak ben manuel gerçekleştireceğim.

Manuel doğrulama gerektiren senaryolar için kontrol listesi hazırla.

Gerçekleştirilmeyen emülatör testlerini başarılı olarak raporlama.

Mevcut test kodlarını silme.

## 38. Geçici süreçlerin temizlenmesi

Test ve doğrulama amacıyla başlattığın geçici süreçlerin PID değerlerini takip et.

İşlem tamamlandığında:

- Kendi başlattığın geçici Maven süreçlerini kapat.
- Kendi başlattığın geçici Java süreçlerini kapat.
- Kendi başlattığın geçici backend süreçlerini kapat.
- Geçici test kaynaklarını uygun şekilde temizle.
- 8082 portunun son durumunu kontrol et.

Görev başarılı veya başarısız olsa da geçici süreçleri açık bırakma.

Geliştiricinin başlattığı süreçleri izinsiz kapatma.

CRM süreçlerine müdahale etme.

Port çakışmasını çözmek için uygulamanın port numarasını değiştirme.

Görev sonunda hangi süreçlerin kapatıldığını ve 8082 portunun durumunu raporla.

## 39. PDD dokümantasyonu

Bu promptu eksiksiz olarak aşağıdaki dosyaya kaydet:

`prompts/Modules/Tasks/010-task-detail-and-task-start.md`

Mevcut görev modülü dokümantasyonunun devamı olarak aşağıdaki belgeleri oluştur:

`docs/modules/tasks/08-task-detail-requirements.md`

`docs/modules/tasks/09-task-detail-architecture.md`

`docs/modules/tasks/10-task-detail-api-contract.md`

`docs/modules/tasks/11-task-lifecycle-and-start-rules.md`

`docs/modules/tasks/12-task-detail-implementation.md`

`docs/modules/tasks/13-task-detail-test-results.md`

`docs/modules/tasks/14-task-detail-manual-verification-checklist.md`

Mevcut dosya numaralarıyla çakışma bulunuyorsa mevcut dokümantasyon standardını koruyarak uygun numaralandırmayı kullan ve raporla.

Belgelerde aşağıdaki bilgiler bulunmalıdır:

- Geliştirmenin amacı.
- Fonksiyonel gereksinimler.
- Fonksiyonel olmayan gereksinimler.
- Geliştirme kapsamı.
- Flutter bileşen yapısı.
- Backend mimarisi.
- API sözleşmesi.
- Görev durum geçişleri.
- Görev başlatma iş kuralları.
- Transaction yönetimi.
- Eş zamanlı istek güvenliği.
- Görev geçmişi oluşturma kuralları.
- Müşteri ve asansör veri erişimi.
- Telefon ve harita yönlendirmeleri.
- Rol tabanlı erişim.
- Şirket izolasyonu.
- Ana Sayfa ve Görevlerim entegrasyonu.
- Otomatik test sonuçları.
- Manuel doğrulama senaryoları.
- Bilinen sınırlılıklar.
- Sonraki aşamalara bırakılan işlevler.

Mevcut gereksinim kimliklerini kullanarak izlenebilirlik matrisini güncelle.

README dosyasını ve PDD prompt indeksini güncelle.

Önceki PDD promptlarını geriye dönük değiştirme.

Stitch tasarım promptunu ve görselini bu aşamada arşivleme.

## 40. Manuel doğrulama kontrol listesi

Geliştiricinin uygulamayı manuel olarak doğrulayabilmesi için aşağıdaki kontrolleri hazırla:

- Uygulama açıldığında giriş ekranının gösterilmesi.
- Saha personeliyle başarılı giriş.
- Ana Sayfa üzerinden Görev Detayı ekranına geçiş.
- Görevlerim üzerinden Görev Detayı ekranına geçiş.
- Seçilen gerçek görevin bilgilerinin görüntülenmesi.
- Görev özet kartının görünümü.
- Görev durum ve öncelik etiketleri.
- Kontrol listesi ilerlemesi.
- Görev açıklaması.
- Planlama bilgileri.
- Yönetici notları.
- Müşteri bilgileri.
- Müşteriyi Ara işlemi.
- Asansör bilgileri.
- Yol Tarifi Al işlemi.
- Yapılacak işlemler.
- Mevcut ek belgeler.
- Görev geçmişi.
- Görevi Başlat onay penceresi.
- Vazgeç işlemi.
- Gerçek görev başlatma.
- Başlatma sonrasında durum değişikliği.
- Başlatma zamanının kaydedilmesi.
- Görev geçmişinin güncellenmesi.
- Göreve Devam Et butonunun gösterilmesi.
- Görevlerim ekranının güncellenmesi.
- Ana Sayfa istatistiklerinin güncellenmesi.
- Görev durumuna göre farklı butonların görüntülenmesi.
- İptal edilen görevde başlatma işleminin bulunmaması.
- Sabit alt navigasyon.
- Sabit görev işlem butonu.
- İçeriğin dikey kaydırılması.
- Geri dönüş işlemi.
- Filtrelerin korunması.
- Hata durumları.
- Çıkış işlemi.

Her kontrol için gerekli ön koşulu, uygulanacak işlemi ve beklenen sonucu belirt.

Manuel doğrulama tamamlanmadan bu kontrolleri başarılı olarak işaretleme.

## 41. Kabul kriterleri

Bu aşama aşağıdaki koşullar sağlandığında kullanıcı doğrulamasına hazır kabul edilecektir:

- Görev Detayı ekranı verilen Stitch görseline ve mevcut tasarım sistemine uygun.
- Gerçek görev bilgileri backend üzerinden görüntüleniyor.
- Ana Sayfa ve Görevlerim ekranından doğru göreve geçilebiliyor.
- Görev durum ve öncelik bilgileri doğru gösteriliyor.
- Mevcut kontrol listesi ilerlemesi tutarlı gösteriliyor.
- Mevcut planlama, müşteri ve asansör bilgileri görüntüleniyor.
- Geçerli telefon ve adres bilgileriyle ilgili yönlendirmeler çalışıyor.
- Gerçek görev geçmişi görüntüleniyor.
- Görev durumuna göre işlem butonu değişiyor.
- Görev başlatma onay penceresi çalışıyor.
- Görev başlatma işlemi veritabanına kaydediliyor.
- Gerçek başlama zamanı backend tarafından belirleniyor.
- Görev işlem geçmişi transaction içerisinde oluşturuluyor.
- Mükerrer görev başlatma engelleniyor.
- Görev durumu değiştiğinde ilişkili ekranlar güncelleniyor.
- Yetkisiz görev erişimi engelleniyor.
- Şirket izolasyonu korunuyor.
- Sabit alt navigasyon korunuyor.
- Mevcut giriş politikası korunuyor.
- Yükleniyor, hata ve boş veri durumları destekleniyor.
- CRM entegrasyonu yapılmamış.
- Otomatik test sonuçları belgelenmiş.
- Manuel doğrulama kontrol listesi hazırlanmış.
- PDD geliştirme promptu eksiksiz arşivlenmiş.
- Geçici süreçler temizlenmiş.

Mevcut veri modelinin desteklemediği işlevler ve sonraki aşamalara bırakılan ekranlar açıkça belgelenmelidir.

Nihai kullanıcı onayı, geliştiricinin manuel emülatör doğrulamasından sonra verilecektir.

## 42. Sonuç raporu

Geliştirme tamamlandığında aşağıdaki başlıklarda ayrıntılı sonuç raporu sun:

1. Tamamlanan geliştirmeler.
2. Oluşturulan dosyalar.
3. Güncellenen dosyalar.
4. Flutter ekran ve bileşenleri.
5. Backend endpointleri.
6. Görev detay veri akışı.
7. Görev durum geçişleri.
8. Görev başlatma mekanizması.
9. Transaction ve eş zamanlı istek güvenliği.
10. Görev geçmişi yönetimi.
11. Müşteri ve asansör bilgileri.
12. Telefon ve harita yönlendirmeleri.
13. Ana Sayfa ve Görevlerim entegrasyonu.
14. Veritabanı değişiklikleri.
15. Rol tabanlı erişim ve şirket izolasyonu.
16. Backend test sonuçları.
17. Flutter test sonuçları.
18. Flutter analyze sonucu.
19. PDD dokümantasyonu.
20. Manuel doğrulama kontrol listesi.
21. Geçici süreçlerin temizlenme durumu.
22. 8082 portunun son durumu.
23. Görsel referanstan yapılan değişiklikler ve gerekçeleri.
24. Bilinen eksiklikler ve sınırlılıklar.
25. Sonraki aşamalara bırakılan işlevler.
26. Uygulamayı çalıştırmak için gerekli terminal komutları.

Bu aşamada yalnızca belirtilen kapsamı gerçekleştir.

Diğer modüllerin geliştirmesine kendiliğinden başlama.

Git add, commit veya push işlemi gerçekleştirme.

Geliştirme tamamlandıktan sonra kullanıcı onayını bekle.