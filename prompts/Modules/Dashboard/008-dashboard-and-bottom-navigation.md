# PDD-008 – ELEVORA Mobile Ana Sayfa ve Sabit Alt Navigasyon Altyapısının Geliştirilmesi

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

Mevcut projede veritabanı altyapısı, katmanlı mimari, bağımsız mobil kimlik doğrulama sistemi ve giriş ekranı geliştirilmiştir.

Mobil uygulama şu anda CRM web uygulamasından bağımsız olarak çalışmaktadır.

Bu aşamada başarılı giriş sonrasında görüntülenecek teknisyen ana sayfası ve uygulamanın gelecekteki ekranlarında kullanılacak ortak alt navigasyon altyapısı geliştirilecektir.

## 2. PDD çalışma kuralları

Geliştirmeye başlamadan önce:

- AGENTS.md dosyasını oku.
- Mevcut PDD belgelerini incele.
- Önceki mimari ve tasarım kararlarını incele.
- Mevcut Flutter klasör yapısını analiz et.
- Kimlik doğrulama, oturum yönetimi ve yönlendirme mekanizmalarını incele.
- Mevcut tema, renk paleti ve logo varlıklarını incele.
- Veritabanındaki görev ve kullanıcı tablolarının mevcut yapısını incele.

Mevcut mimariyi koru. Gereksiz mimari değişiklikler gerçekleştirme.

Bu promptu herhangi bir özetleme, kısaltma veya yeniden yazma yapmadan aşağıdaki dosyaya kaydet:

`prompts/Modules/Dashboard/008-dashboard-and-bottom-navigation.md`

Prompt indeksini mevcut PDD standardına uygun şekilde güncelle.

Bu geliştirme için ayrıca vereceğim Stitch tasarım görselini görsel referans olarak kullan.

Stitch tasarım promptunu ve tasarım görselini bu aşamada PDD arşivine ekleme. Bunlar daha sonra ayrı bir çalışma kapsamında arşivlenecektir.

## 3. Geliştirmenin kapsamı

Bu aşamada aşağıdaki bileşenleri geliştir:

- Saha personeli ana sayfası.
- Ortak üst uygulama çubuğu.
- Sabit alt navigasyon çubuğu.
- Günlük görev istatistikleri.
- Günlük ilerleme göstergesi.
- Acil görev kartları.
- Bugünkü görevler.
- Yaklaşan bakımlar.
- Hızlı işlemler.
- Tekrar kullanılabilir ortak Flutter bileşenleri.
- Kimlik doğrulama sonrası role bağlı yönlendirme.
- Ana sayfanın ihtiyaç duyduğu veri erişim altyapısı.
- İlgili otomatik testler ve PDD belgeleri.

Diğer modüllerin kapsamlı ekranlarını henüz geliştirme.

## 4. Görsel referansa bağlılık

Sana vereceğim Stitch tasarım görselini ana sayfanın temel görsel referansı olarak kullan.

Görseli ayrıntılı şekilde incele ve Flutter ile mümkün olduğunca yüksek görsel doğrulukta uygula.

Aşağıdaki özellikleri koru:

- Bileşenlerin yerleşimi.
- Kartların boyutları ve oranları.
- Renk paleti.
- Tipografi.
- İkonlar.
- Durum etiketleri.
- Bölümler arasındaki boşluklar.
- Üst uygulama çubuğu.
- Alt navigasyon çubuğu.
- Genel görsel hiyerarşi.

Kendi kararınla farklı bir tasarım oluşturma.

Mevcut ELEVORA logosunu kullan. Logoyu yeniden tasarlama.

Tasarım görselini tek bir resim olarak ekrana yerleştirme. Bütün bileşenleri gerçek, tekrar kullanılabilir Flutter widget'larıyla geliştir.

Görselde yer alan temsili kullanıcı ve görev bilgilerini gerçek uygulama verileri olarak kabul etme.

## 5. Kurumsal tasarım standartları

Mevcut giriş ekranının tasarım dilini koru.

Renk paleti:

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
| Hata ve acil durum | #DC2626 |
| Bilgilendirme | #2563EB |

Mevcut tema altyapısını yeniden kullan. Aynı renkleri farklı dosyalarda gereksiz şekilde tekrar tanımlama.

Türkçe karakter desteğini ve mevcut yazı tipi ailesini koru.

Referans ekran boyutu 390 × 844 mantıksal pikseldir. Ancak ekranı sabit genişlik ve yüksekliğe bağımlı geliştirme.

## 6. Ana sayfa yerleşimi

Ana sayfa aşağıdaki bölümlerden oluşmalıdır:

1. Sabit üst uygulama çubuğu.
2. Kullanıcı karşılama alanı.
3. Günlük görev özeti.
4. Günlük ilerleme göstergesi.
5. Acil görevler.
6. Bugünkü görevler.
7. Yaklaşan bakımlar.
8. Hızlı işlemler.
9. Sabit alt navigasyon çubuğu.

Ana içerik dikey olarak kaydırılabilir olmalıdır.

Üst uygulama çubuğu ve alt navigasyon çubuğu kaydırma sırasında sabit kalmalıdır.

İçerik alt navigasyon çubuğunun altında kalmamalıdır.

SafeArea ve uygun responsive Flutter bileşenleri kullanılmalıdır.

## 7. Üst uygulama çubuğu

Üst uygulama çubuğunda:

- Mevcut ELEVORA logosu.
- Tasarım referansına uygun ürün adı.
- Bildirim ikonu.
- Okunmamış bildirim sayısı için rozet.

bulunmalıdır.

Bildirim sayısı gerçek veriden elde edilmelidir. Henüz bildirim yoksa rozet gösterilmemelidir.

Bildirimler ekranı bu aşamada geliştirilmemelidir. Bildirim ikonunun gelecekte ilgili ekrana bağlanabileceği yönlendirme altyapısı hazırlanmalıdır.

Hamburger menü veya yan navigasyon ekleme.

## 8. Kullanıcı karşılama alanı

Karşılama alanında aşağıdaki bilgiler gösterilmelidir:

- Giriş yapan kullanıcının adı ve soyadı.
- Kullanıcının unvanı veya rolüne uygun açıklama.
- Bağlı olduğu şirketin adı.
- Güncel tarih.
- Profil fotoğrafı veya kullanıcı baş harflerinden oluşan avatar.

Kullanıcı bilgilerini mevcut kimlik doğrulama ve oturum altyapısından al.

Ahmet Yılmaz veya Yıldız Asansör gibi tasarımda yer alan örnek değerleri sabit uygulama verisi olarak kullanma.

Profil fotoğrafı bulunmuyorsa kullanıcı baş harflerini göster.

Tarih Türkçe ve dinamik olarak oluşturulmalıdır.

## 9. Günlük görev özeti

2 × 2 kart düzeninde aşağıdaki dört istatistiği göster:

- Toplam Görev
- Bekleyen
- Devam Eden
- Tamamlanan

İstatistikler giriş yapan saha personeline ait olmalıdır.

Başka kullanıcılara veya başka şirketlere ait görevler dahil edilmemelidir.

Günlük görev hesaplamalarında mevcut veritabanı durum değerlerini ve iş kurallarını esas al.

İstatistik değerlerini sabit olarak yazma.

Her istatistik kartı gelecekte ilgili durum filtresiyle Görevler ekranına yönlendirme yapabilecek şekilde hazırlanmalıdır.

## 10. Günlük ilerleme göstergesi

Günlük tamamlanan görev sayısının toplam günlük görev sayısına oranını göster.

İlerleme alanında:

- Günlük İlerleme başlığı.
- Yüzdelik ilerleme değeri.
- Tamamlanan görev sayısı.
- Toplam görev sayısı.
- Yatay ilerleme çubuğu.

bulunmalıdır.

Toplam görev sayısı sıfır olduğunda sıfıra bölme hatası oluşmamalıdır.

Görev bulunmadığında uygun sıfır değerleri gösterilmelidir.

## 11. Acil görevler

Giriş yapan saha personeline atanmış acil ve tamamlanmamış görevleri göster.

Görev kartlarında mevcut veri modelinin desteklediği ölçüde aşağıdaki bilgiler bulunmalıdır:

- Görev türü.
- Görev numarası.
- Müşteri bilgisi.
- Asansör bilgisi.
- Görev açıklaması.
- Konum.
- Görev durumu.
- Öncelik.
- Görevi Görüntüle işlemi.

Acil görevler görsel olarak diğer görevlerden ayrılmalıdır.

Acil görev bulunmuyorsa uygun bir boş durum bileşeni göster.

Acil görev bilgisi yalnızca renk ile değil, metin ve ikon ile de ifade edilmelidir.

## 12. Bugünkü görevler

Giriş yapan saha personeline atanmış bugünkü görevleri listele.

Ana sayfada en fazla üç görev ön izlemesi göster.

Görevleri planlanan zamanlarına göre sırala. Aynı zaman değerine sahip görevlerde tutarlı bir ikincil sıralama kullan.

Görev kartlarında mevcut veri modelinin desteklediği müşteri, asansör, görev türü, saat, konum, durum ve öncelik bilgileri gösterilmelidir.

Görev kartlarının tamamı dokunulabilir olmalıdır.

Tümünü Gör bağlantısı gelecekte Görevler ekranına yönlendirme yapabilecek şekilde hazırlanmalıdır.

Görev Detayı ekranını bu aşamada geliştirme.

## 13. Yaklaşan bakımlar

Giriş yapan saha personeline atanmış gelecekteki planlı bakım görevlerini göster.

Bakım kartlarında:

- Planlanan tarih.
- Gün bilgisi.
- Müşteri adı.
- Asansör bilgisi.
- Bakım türü.
- Planlanan saat.

bulunmalıdır.

Mevcut veri modelinde bulunmayan alanlar için sahte veri üretme.

Yaklaşan bakım bulunmuyorsa uygun bir boş durum göster.

Takvimi Gör bağlantısı gelecekte Takvim ekranına yönlendirme yapabilecek şekilde hazırlanmalıdır.

## 14. Hızlı işlemler

Tasarım görseline uygun olarak aşağıdaki dört hızlı işlem bileşenini oluştur:

- Görevlerim
- Takvimim
- Müşteriler
- İşlem Geçmişi

Bu bileşenleri ortak ve tekrar kullanılabilir widget yapısıyla geliştir.

Henüz tamamlanmamış modüller için kullanıcıya anlaşılır bir bilgilendirme göster.

Saha personeline şirket yönetimi, personel oluşturma, görev atama veya finans yönetimi gibi yetkisi dışındaki işlemleri sunma.

## 15. Sabit alt navigasyon altyapısı

Alt navigasyon çubuğu yalnızca ana sayfaya özel bir widget olmamalıdır.

Gelecekte geliştirilecek ana uygulama ekranlarında ortak olarak kullanılacak bir navigasyon kabuğu oluştur.

Mevcut mimariye uygun bir AppShell veya MainNavigationShell yapısı kullanılabilir.

Alt navigasyon sekmeleri soldan sağa şu sırada olmalıdır:

1. Ana Sayfa
2. Görevler
3. Takvim
4. Müşteriler
5. Ayarlar

Alt navigasyon özellikleri:

- Ekranın en altında sabit konum.
- Beyaz arka plan.
- Beş eşit genişlikte sekme.
- Tasarım referansına uygun çizgisel ikonlar.
- İkonların altında Türkçe sekme adları.
- Aktif sekmede turkuaz vurgu.
- Pasif sekmelerde gri renk.
- Alt sistem güvenli alanına uyum.
- Kaydırma sırasında sabit kalma.

Instagram benzeri sabit bir ana navigasyon deneyimi sağla.

Sekmeler arasında geçiş yapılırken navigasyon kabuğu korunmalıdır.

Mevcut yönlendirme mimarisiyle uyumlu olması durumunda IndexedStack kullanılabilir.

Giriş ekranında alt navigasyon çubuğu bulunmamalıdır.

Asansörler için ayrı bir navigasyon sekmesi oluşturma. Asansörlere gelecekte müşteri detayları veya görev detayları üzerinden erişilecektir.

## 16. Henüz geliştirilmeyen ekranlar

Bu aşamada aşağıdaki ekranların kapsamlı geliştirmesini yapma:

- Görevler
- Görev Detayı
- Takvim
- Müşteriler
- Müşteri Detayı
- Asansör Detayı
- Ayarlar
- Bildirimler
- İşlem Geçmişi

Navigasyon altyapısının test edilebilmesi için gerektiğinde geçici ekranlar oluştur.

Geçici ekranlarda ilgili ekranın adı ve geliştirme aşamasında olduğunu belirten sade bir açıklama bulunmalıdır.

Bu ekranları tamamlanmış modüller olarak raporlama.

Mevcut çıkış yapma işlevini geçici Ayarlar ekranından erişilebilir tut.

## 17. Rol tabanlı yönlendirme

Mevcut iki kullanıcı rolünü koru:

- COMPANY_ADMIN
- FIELD_PERSONNEL

FIELD_PERSONNEL rolüyle başarılı giriş yapan kullanıcı geliştirilen teknisyen ana sayfasına yönlendirilmelidir.

COMPANY_ADMIN rolüyle giriş yapan kullanıcı teknisyen ana sayfasına zorunlu olarak yönlendirilmemelidir.

Şirket yöneticisine ait ana sayfa daha sonra ayrı bir tasarım referansıyla geliştirilecektir.

Bu nedenle şirket yöneticisinin mevcut geçici başarılı giriş ekranını ve çıkış yapma işlevini koru.

Mevcut rol tabanlı yetkilendirme mekanizmasını bozma.

Oturumu bulunmayan kullanıcı korumalı ana sayfaya erişememelidir.

Oturum geçersiz olduğunda mevcut oturum yönetimi kuralları uygulanmalıdır.

## 18. Backend ve veri erişim altyapısı

Ana sayfayı yalnızca sabit örnek verilerle çalışan bir görsel prototip olarak geliştirme.

Mevcut bağımsız mobil backend ve PostgreSQL veritabanını kullan.

Öncelikle mevcut tabloları, sütunları, entity sınıflarını ve iş kurallarını incele.

Ana sayfa için gerekli verileri sağlayan mevcut bir endpoint yoksa mevcut API standartlarına uygun bir endpoint geliştir.

Önerilen endpoint:

`GET /api/dashboard/summary`

Endpoint aşağıdaki bilgileri sağlayabilmelidir:

- Günlük görev istatistikleri.
- Günlük tamamlanma bilgisi.
- Acil görevler.
- Bugünkü görevler.
- Yaklaşan bakım görevleri.
- Okunmamış bildirim sayısı.

Mevcut kullanıcı bilgileri için uygun olduğu sürece mevcut `/api/auth/me` endpointini yeniden kullan.

Controller, service, repository, DTO ve mapper sorumluluklarını mevcut katmanlı mimariye uygun şekilde ayır.

Flutter tarafında model, service, repository, provider ve ekran sorumluluklarını koru.

UI içerisinde doğrudan HTTP isteği veya veri erişim mantığı yazma.

Kullanıcı ve şirket kimliğini doğrulanmış oturumdan elde et. İstemciden gelen kullanıcı veya şirket kimliklerine güvenme.

Mevcut veritabanı şemasının yeterli olduğu durumlarda yeni migration oluşturma.

Yeni migration zorunluysa önce gerekçesini belirle. Mevcut V1, V2 ve V3 migration dosyalarını değiştirme.

Mevcut görev tablosu veya diğer tablolar ihtiyaç duyulan bazı bilgileri desteklemiyorsa bunu raporla. Henüz tasarlanmamış iş kurallarını kendi kararınla oluşturma.

## 19. CRM entegrasyonu yasağı

Bu aşamada CRM web projesiyle herhangi bir entegrasyon gerçekleştirme.

Aşağıdaki kaynaklara müdahale etme:

- `C:\crm Bitirme\CRM`
- `crm_system_db`
- 8081 portundaki CRM backend
- CRM kullanıcı hesapları
- CRM API endpointleri

Mobil uygulama yalnızca kendi backend'i ve `elevora_mobile_db` veritabanıyla çalışmalıdır.

Mevcut pasif CRM entegrasyon altyapısını silme veya etkinleştirme.

## 20. Temsili test verileri

Ana sayfanın görsel ve işlevsel olarak doğrulanabilmesi için test ortamında kontrollü görev verileri kullanılabilir.

Test verileri:

- Yalnızca mobil sistem içerisinde oluşturulmalıdır.
- Mevcut test organizasyonuna ve ilgili test personeline bağlı olmalıdır.
- Gerçek müşteri verileri olarak sunulmamalıdır.
- Üretim ortamında otomatik oluşturulmamalıdır.
- Tekrar çalıştırıldığında mükerrer kayıt oluşturmamalıdır.
- Mevcut kullanıcı hesaplarına ve parolalara zarar vermemelidir.

Test fixture veya kontrollü yerel demo veri oluşturma yöntemini kullan.

Test verileri ile gerçek uygulama verileri birbirinden ayrılmalıdır.

Ana sayfanın görev bulunmayan durumda da doğru çalıştığını doğrula.

## 21. Ortak Flutter bileşenleri

Mevcut klasör yapısına uygun olarak aşağıdaki tekrar kullanılabilir bileşenleri oluştur veya mevcut bileşenleri genişlet:

- Ortak AppBar.
- Ortak alt navigasyon.
- İstatistik kartı.
- Görev kartı.
- Acil görev kartı.
- Bakım kartı.
- Görev durum etiketi.
- Öncelik etiketi.
- Bölüm başlığı.
- Profil avatarı.
- Hızlı işlem kartı.
- İlerleme göstergesi.
- Boş durum bileşeni.
- Yükleniyor bileşeni.
- Hata durumu bileşeni.

Bütün ana sayfayı tek bir büyük Dart dosyasında geliştirme.

Mevcut kod standartlarını ve klasör organizasyonunu koru.

Gereksiz üçüncü taraf paketleri ekleme.

## 22. Yükleniyor, hata ve boş durumlar

Ana sayfa aşağıdaki durumları desteklemelidir:

- İlk veri yükleniyor.
- Veriler başarıyla yüklendi.
- Görev bulunamadı.
- Acil görev bulunamadı.
- Yaklaşan bakım bulunamadı.
- Backend bağlantısı kurulamadı.
- Sunucu hatası oluştu.
- Oturum geçersiz veya süresi dolmuş.

Bağlantı hatalarında kullanıcıya Türkçe ve anlaşılır mesaj göster.

Uygun durumlarda Tekrar Dene işlemi sun.

Aşağı çekerek yenileme özelliğini destekle.

Backend hatası oluştuğunda sabit örnek veriler göstererek hatayı gizleme.

## 23. Güvenlik gereksinimleri

Aşağıdaki kuralları backend ve frontend seviyesinde uygula:

- Kimlik doğrulaması olmayan kullanıcı ana sayfa verilerine erişememelidir.
- Saha personeli yalnızca kendisine atanmış görevleri görüntüleyebilmelidir.
- Şirketler arasında veri izolasyonu korunmalıdır.
- Başka personelin görevleri istatistiklere dahil edilmemelidir.
- Rol kontrolü yalnızca Flutter arayüzüne bırakılmamalıdır.
- JWT ve refresh token yönetimi korunmalıdır.
- Parola, token veya diğer hassas bilgiler loglara yazılmamalıdır.
- Mevcut kimlik doğrulama testleri bozulmamalıdır.

## 24. Otomatik test gereksinimleri

Mevcut test altyapısına uygun unit, integration ve Flutter widget testleri oluştur.

En az aşağıdaki senaryoları doğrula:

| No | Test senaryosu |
|---|---|
| 1 | Saha personelinin başarılı giriş sonrası ana sayfaya yönlendirilmesi |
| 2 | Şirket admininin mevcut ekranına yönlendirilmesi |
| 3 | Oturumsuz kullanıcının korumalı ekrana erişememesi |
| 4 | Kullanıcı bilgilerinin doğru görüntülenmesi |
| 5 | Günlük toplam görev sayısının doğru hesaplanması |
| 6 | Bekleyen görev sayısının doğru hesaplanması |
| 7 | Devam eden görev sayısının doğru hesaplanması |
| 8 | Tamamlanan görev sayısının doğru hesaplanması |
| 9 | Günlük ilerleme oranının doğru hesaplanması |
| 10 | Sıfır görev durumunda hesaplama hatası oluşmaması |
| 11 | Acil görevlerin doğru filtrelenmesi |
| 12 | Bugünkü görevlerin doğru sıralanması |
| 13 | Bugünkü görev ön izlemesinin üç kayıtla sınırlandırılması |
| 14 | Yaklaşan bakımların doğru filtrelenmesi |
| 15 | Başka personelin görevlerinin gösterilmemesi |
| 16 | Başka şirketin verilerine erişilememesi |
| 17 | Yetkisiz rolün teknisyen endpointine erişememesi |
| 18 | Yükleniyor durumunun görüntülenmesi |
| 19 | Boş durumların görüntülenmesi |
| 20 | Backend hatasının doğru yönetilmesi |
| 21 | Tekrar Dene işleminin çalışması |
| 22 | Beş alt navigasyon sekmesinin görüntülenmesi |
| 23 | Sekmeler arasında geçiş yapılabilmesi |
| 24 | Kaydırma sırasında alt navigasyonun korunması |
| 25 | Giriş ekranında alt navigasyon bulunmaması |
| 26 | Çıkış işleminin doğru çalışması |
| 27 | Farklı ekran boyutlarında taşma oluşmaması |
| 28 | CRM kapalıyken ana sayfanın çalışması |
| 29 | Okunmamış bildirim sayısının doğru gösterilmesi |
| 30 | Ana sayfanın yeniden yenilenebilmesi |

Mevcut testleri de yeniden çalıştır.

Başarısız testleri gizleme veya testleri geçirebilmek için güvenlik kontrollerini kaldırma.

Gerçekleşmeyen testleri başarılı olarak raporlama.

## 25. Emülatör üzerinde görsel doğrulama

Ana sayfayı mevcut Pixel 6a Android emülatörü üzerinde çalıştır.

Aşağıdaki kontrolleri gerçekleştir:

- Stitch görseliyle tasarım uyumu.
- Renk ve tipografi uyumu.
- Kartların doğru yerleşimi.
- Türkçe karakterlerin doğru görüntülenmesi.
- Üst uygulama çubuğunun sabit kalması.
- Alt navigasyon çubuğunun sabit kalması.
- Dikey kaydırmanın çalışması.
- İçerik taşması bulunmaması.
- Kullanıcı bilgilerinin doğru görüntülenmesi.
- Görev verilerinin doğru görüntülenmesi.
- Boş ve hata durumlarının doğru görüntülenmesi.
- Sekme geçişlerinin çalışması.

Mümkünse ana sayfanın üst, orta ve alt bölümlerine ait doğrulama ekran görüntüleri oluştur.

Emülatör doğrulaması gerçekleştirilemiyorsa nedenini açıkça raporla.

## 26. PDD dokümantasyonu

Aşağıdaki belgeleri oluştur:

`prompts/Modules/Dashboard/008-dashboard-and-bottom-navigation.md`

`docs/modules/dashboard/01-dashboard-requirements.md`

`docs/modules/dashboard/02-dashboard-architecture.md`

`docs/modules/dashboard/03-dashboard-api-contract.md`

`docs/modules/dashboard/04-dashboard-implementation.md`

`docs/modules/dashboard/05-dashboard-test-results.md`

`docs/modules/dashboard/06-dashboard-visual-verification.md`

`docs/architecture/03-mobile-navigation-architecture.md`

Mevcut dokümantasyon organizasyonuyla isim veya numara çakışması bulunuyorsa mevcut standardı koruyarak uygun isimlendirme yap ve raporla.

Belgelerde aşağıdaki bilgiler bulunmalıdır:

- Geliştirmenin amacı ve kapsamı.
- Fonksiyonel gereksinimler.
- Fonksiyonel olmayan gereksinimler.
- Mimari kararlar.
- Flutter bileşen yapısı.
- Backend veri akışı.
- API sözleşmesi.
- Rol ve şirket izolasyonu.
- Test senaryoları.
- Gerçek test sonuçları.
- Görsel doğrulama sonuçları.
- Bilinen sınırlılıklar.
- Henüz geliştirilmeyen modüller.

Mevcut gereksinim kimliklerini kullanarak izlenebilirlik matrisini güncelle.

README dosyasını ve PDD prompt indeksini güncelle.

Stitch tasarım promptunu bu aşamada arşivleme.

## 27. Geçici süreçlerin temizlenmesi

AGENTS.md dosyasındaki süreç yönetimi kurallarına kesinlikle uy.

Test ve doğrulama için başlattığın geçici Maven, Java ve backend süreçlerini işlem sonunda kapat.

Başlattığın süreçlerin PID değerlerini takip et.

Görevin başarılı veya başarısız olmasından bağımsız olarak kendi geçici süreçlerini temizle.

8082 portunun son durumunu kontrol et.

Geliştiricinin başlattığı süreçleri izinsiz kapatma.

Mevcut Android emülatörünü kapatma.

CRM süreçlerine müdahale etme.

Port çakışmasını çözmek için uygulamanın port numarasını değiştirme.

## 28. Kabul kriterleri

Bu aşama aşağıdaki koşullar sağlandığında tamamlanmış kabul edilecektir:

- Saha personeli başarılı giriş sonrası ana sayfayı görüntüleyebiliyor.
- Ana sayfa verilen Stitch tasarım görseline uygun.
- Kullanıcı bilgileri gerçek oturumdan alınıyor.
- Görev istatistikleri gerçek mobil backend verilerinden elde ediliyor.
- Ortak alt navigasyon altyapısı çalışıyor.
- Beş ana navigasyon sekmesi bulunuyor.
- Ana içerik kaydırılabilir durumda.
- Üst ve alt uygulama çubukları sabit kalıyor.
- Yükleniyor, hata ve boş durumlar destekleniyor.
- Rol ve şirket izolasyonu korunuyor.
- Şirket admininin mevcut giriş akışı bozulmamış.
- Mevcut kimlik doğrulama sistemi çalışıyor.
- CRM entegrasyonu yapılmamış.
- Otomatik test sonuçları belgelenmiş.
- PDD promptu eksiksiz arşivlenmiş.
- Geçici backend süreçleri temizlenmiş.

## 29. Sonuç raporu

Geliştirme tamamlandığında aşağıdaki başlıklarda ayrıntılı sonuç raporu sun:

1. Tamamlanan geliştirmeler.
2. Oluşturulan dosyalar.
3. Güncellenen dosyalar.
4. Flutter bileşenleri.
5. Backend endpointleri.
6. Veritabanı değişiklikleri.
7. Rol tabanlı yönlendirme.
8. Güvenlik ve şirket izolasyonu.
9. Otomatik test sonuçları.
10. Emülatör doğrulama sonuçları.
11. PDD dokümantasyonu.
12. Geçici süreçlerin temizlenme durumu.
13. 8082 portunun son durumu.
14. Bilinen eksiklikler ve sınırlılıklar.
15. Uygulamayı geliştiricinin çalıştırması için gerekli terminal komutları.

Bu aşamada yalnızca belirtilen kapsamı gerçekleştir.

Diğer modüllerin geliştirmesine kendiliğinden başlama.

Git add, commit veya push işlemi gerçekleştirme.

Geliştirme tamamlandıktan sonra kullanıcı onayını bekle.