# PDD-014 – Kullanılan Malzemeler ve Parça Yönetimi Modülünün Geliştirilmesi

## 1. Proje bağlamı

ELEVORA Mobile – Asansör Bakım ve Teknik Servis Yönetimi uygulamasının sekizinci kullanıcı arayüzü olan Kullanılan Malzemeler ve Parça Yönetimi modülünü geliştir.

Proje dizini:

`C:\Mobil\ELEVORA Mobile`

Mevcut teknolojiler:

- Frontend: Flutter ve Dart.
- Backend: Java 17 ve Spring Boot.
- Veritabanı: PostgreSQL.
- Veritabanı migration yönetimi: Flyway.
- Backend portu: 8082.
- Mobil platform: Android.
- Kimlik doğrulama: JWT tabanlı bağımsız mobil kimlik doğrulama sistemi.
- Mimari: Mevcut katmanlı frontend ve backend mimarisi.

Mevcut teknoloji sürümlerini proje dosyalarından doğrula. Gereksiz teknoloji veya sürüm değişikliği yapma.

## 2. Zorunlu PDD prompt arşivleme işlemi

Herhangi bir kodlama veya veritabanı değişikliği yapmadan önce bu promptun tamamını, hiçbir cümlesini değiştirmeden, özetlemeden veya yeniden yorumlayarak yazmadan aşağıdaki dosyaya kaydet:

`prompts/Modules/Materials/014-material-and-part-management.md`

Aşağıdaki kuralları uygula:

- Promptun orijinal içeriğini eksiksiz sakla.
- Markdown biçimini koru.
- Prompt indeksi olan `prompts/README.md` dosyasını güncelle.
- Önceki PDD promptlarını değiştirme.
- Kaynak ve arşiv içeriğinin SHA-256 eşleşmesini doğrula.
- Doğrulama sonucunu geliştirme raporunda belirt.
- Daha sonra kullanıcı tarafından verilen ek kararları PDD-014-A, PDD-014-B şeklinde ayrı dosyalarda sakla.
- Düzeltme promptlarını PDD-014-R01 şeklinde ayrı arşivle.
- Doğrulama promptlarını PDD-014-V01 şeklinde ayrı arşivle.

Stitch tasarım promptu kullanıcı tarafından daha sonra sağlanacaktır. Şu aşamada Stitch promptunu tahmin ederek oluşturma veya mevcut geliştirme promptuyla birleştirme.

Kullanıcı tarafından ayrıca paylaşılan ekran görselini tasarım referansı olarak kullan.

## 3. Önceki modüllerin incelenmesi

Geliştirmeye başlamadan önce aşağıdaki modülleri ve bunlara ait PDD belgelerini incele:

- PDD-001: Proje mimarisi.
- PDD-002: Fonksiyonel ve fonksiyonel olmayan gereksinimler.
- PDD-003: Veritabanı tasarımı.
- PDD-004: Veritabanı kurulumu.
- PDD-005 ve ilgili revizyonlar: Kimlik doğrulama.
- PDD-006: Giriş ekranı.
- PDD-007: Bağımsız mobil kimlik doğrulama.
- PDD-008: Ana Sayfa.
- PDD-009: Görevlerim.
- PDD-010: Görev Detayı.
- PDD-011: Bakım İşlemi.
- PDD-012 ve ek kararları: Arıza ve Servis İşlemi.
- PDD-013 ve ek kararları: Fotoğraf ve Belge Yönetimi.

Mevcut kodları, migration dosyalarını, API sözleşmelerini, rol yetkilerini ve ortak Flutter bileşenlerini incele.

Çalışan modülleri yeniden yazma.

## 4. Modülün amacı

Teknisyenin kendisine atanmış bir görev kapsamında:

- Kullanılan malzemeleri kaydetmesini.
- Değiştirilen parçaları kaydetmesini.
- Malzeme miktarlarını düzenlemesini.
- Eski ve yeni parça bilgilerini saklamasını.
- Seri numarası takibi yapmasını.
- Parça değişim nedenini açıklamasını.
- Parça fotoğraflarını ilişkilendirmesini.
- Ek malzeme ihtiyacını bildirmesini.
- Malzeme kullanılmadığını belirtmesini.

sağlayan ortak bir görev işlem modülü geliştir.

Bu ekran bir ERP, depo yönetimi, satın alma veya finans yönetimi ekranı değildir.

## 5. Modül kapsamı

Bu aşamada aşağıdaki işlemleri tamamla:

- Göreve bağlı malzeme kayıtlarının listelenmesi.
- Malzeme kataloğundan seçim.
- Malzeme ekleme.
- Malzeme düzenleme.
- Malzeme kaydını kaldırma.
- Parça değişimi ekleme.
- Parça değişimi düzenleme.
- Parça değişimi kaydını kaldırma.
- Eski ve yeni parça bilgilerinin görüntülenmesi.
- Fotoğraf ilişkilendirme.
- Malzeme kullanım durumunun kaydedilmesi.
- Ek malzeme ihtiyacı bildirme.
- Arama, filtreleme ve sıralama.
- Gerçek zamanlı kayıt özetleri.
- Backend doğrulamaları.
- Yetkilendirme.
- Veritabanı kalıcılığı.
- Otomatik testler.
- PDD dokümantasyonu.

## 6. Kapsam dışında bırakılan işlemler

Aşağıdaki özellikleri bu aşamada geliştirme:

- Genel stok yönetimi.
- Depo oluşturma.
- Stok kartı oluşturma kullanıcı arayüzü.
- Stok giriş ve çıkış yönetimi.
- Stok transferi.
- Satın alma siparişi.
- Malzeme fiyatlandırması.
- Maliyet hesaplama.
- Fatura oluşturma.
- Finansal işlemler.
- CRM entegrasyonu.
- Yönetici onayı.
- Müşteri imzası.
- Ortak İşlem Özeti ekranının tamamının geliştirilmesi.
- PDF servis raporu oluşturma.

Bu özellikler için sahte çalışan ekran veya sahte başarılı API sonucu oluşturma.

## 7. Ortak ekran mimarisi

Bakım, arıza ve servis görevleri için üç ayrı malzeme yönetimi ekranı oluşturma.

Görev kimliği ve görev türüne göre dinamik çalışan tek bir ortak ekran geliştir.

Mevcut proje isimlendirme kurallarına uygun olmak koşuluyla aşağıdaki dosya yapısını değerlendir:

- `material_management_screen.dart`
- `material_management_provider.dart`
- `material_management_repository.dart`
- `material_management_service.dart`
- İlgili model ve ortak widget dosyaları.

Mevcut mimari farklı bir isimlendirme veya katman yapısı kullanıyorsa ona uyum sağla.

## 8. Stitch tasarımının uygulanması

Kullanıcı tarafından verilen ekran görselini temel tasarım referansı olarak kullan.

Görseli körü körüne kopyalamak yerine mevcut Flutter uygulamasının kurumsal tasarım sistemiyle uyumlu şekilde uygula.

Aşağıdaki renkleri koru:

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
| Hata | #DC2626 |
| Bilgilendirme | #2563EB |

Mevcut tema sınıflarını ve ortak bileşenleri kullan.

Yeni bir tasarım sistemi oluşturma.

Bütün kullanıcı arayüzü metinleri Türkçe olmalıdır.

## 9. Ekran yerleşimi

Ekran aşağıdaki bölümlerden oluşmalıdır:

1. Sabit üst uygulama çubuğu.
2. Görev özet kartı.
3. Malzeme kullanım istatistikleri.
4. Yeni kayıt ekleme işlemleri.
5. Malzeme kullanım durumu.
6. Malzeme ve parça sekmeleri.
7. Arama ve filtreleme.
8. Kullanılan malzemeler listesi.
9. Değiştirilen parçalar listesi.
10. Ek malzeme ihtiyacı.
11. Bilgilendirme kartı.
12. Kayıt durumu.
13. Sabit Kaydet ve Göreve Dön butonu.
14. Mevcut sabit alt navigasyon çubuğu.

Ana içerik dikey olarak kaydırılabilir olmalıdır.

## 10. Üst uygulama çubuğu

Başlık:

**Malzeme ve Parçalar**

Sol tarafta geri dönüş oku, sağ tarafta mevcut bildirim bileşeni bulunmalıdır.

Geri dönüş işlemi kullanıcıyı geldiği görev işlem ekranına yönlendirmelidir.

Mevcut bildirim altyapısı henüz tamamlanmamışsa yeni sahte bildirim sistemi oluşturma.

## 11. Görev özet kartı

Görev özet kartında mevcut verilerin desteklediği ölçüde aşağıdaki bilgiler gösterilmelidir:

- Görev türü.
- Görev numarası.
- Müşteri.
- Bina.
- Asansör.
- Görevli personel.
- Görev durumu.

Bilgiler gerçek backend verilerinden gelmelidir.

Stitch görselindeki örnek müşteri, görev numarası, teknisyen veya asansör bilgilerini uygulama koduna sabit olarak ekleme.

Mevcut veritabanında bulunmayan bilgileri gerçekmiş gibi üretme.

Kartın altında şu açıklamayı göster:

“Eklenen malzeme ve parçalar bu görevle ilişkilendirilecektir.”

## 12. Malzeme kullanım istatistikleri

Üç kompakt istatistik kartı oluştur:

- Malzeme Çeşidi.
- Kullanılan Miktar.
- Parça Değişimi.

İstatistikler aktif görev kayıtlarından hesaplanmalıdır.

Aynı malzemenin farklı kullanım kayıtları bulunuyorsa malzeme çeşidi hesaplamasında benzersiz katalog kimliklerini dikkate al.

Farklı ölçü birimlerini birbirine ekleme.

Örneğin 2 adet, 3 metre ve 1 litre malzeme kullanımını 6 adet olarak gösterme.

Ölçü birimine göre ayrı toplamlar göster.

Parça değişiminde kullanılan yeni parçanın miktarını toplam kullanım miktarına ikinci kez ekleme.

Silinmiş kayıtları aktif istatistiklere dahil etme.

## 13. Hızlı işlem kartları

“Yeni Kayıt Ekle” başlığı altında iki işlem kartı oluştur.

Malzeme Ekle:

- Malzeme seçme penceresini açmalıdır.
- Alt açıklama: “Listeden malzeme seç”.

Parça Değişimi:

- Parça değişimi kayıt formunu açmalıdır.
- Alt açıklama: “Değiştirilen parçayı kaydet”.

Düzenleme yetkisi olmayan kullanıcılarda bu işlemleri devre dışı bırak.

## 14. Malzeme kullanım durumu

Aşağıdaki soruyu göster:

“Bu görevde malzeme kullanıldı mı?”

Seçenekler:

- Evet, malzeme kullanıldı.
- Hayır, malzeme kullanılmadı.

Henüz kullanıcı seçim yapmadıysa sistem bunu otomatik olarak Hayır kabul etmemelidir.

Malzeme kullanım durumunun kalıcı olarak saklanmasını sağla.

Hayır seçiliyken yeni malzeme ve parça ekleme işlemleri devre dışı bırakılmalıdır.

Mevcut kayıtlar varken Hayır seçilirse kayıtları sessizce silme.

Mevcut kayıtlarla kullanım durumunun çelişmesini backend seviyesinde engelle.

Malzeme kullanılmaması tek başına görevin tamamlanmasına engel olmamalıdır.

Bu durumun mevcut bakım ve arıza hazırlık kurallarıyla ilişkisini incele. Yeni bir zorunlu tamamlanma koşulu eklemeden önce kullanıcı onayı al.

## 15. Sekmeler

Aşağıdaki sekmeleri oluştur:

- Tümü.
- Malzemeler.
- Parça Değişimi.

Sekme kayıt sayıları gerçek verilerden hesaplanmalıdır.

Tümü sekmesi aktif kayıtları çift göstermemelidir.

Parça değişimine bağlı kullanım kaydı ile normal malzeme kullanım kaydının kullanıcı arayüzündeki ayrımını açıkça tanımla.

## 16. Arama, filtreleme ve sıralama

Arama alanı:

“Malzeme adı veya kodu ara...”

Arama aşağıdaki alanları desteklemelidir:

- Malzeme adı.
- Malzeme kodu.
- İlgili kayıt türü.

Filtreleme seçenekleri:

- Malzeme kategorisi.
- İşlem türü.
- Eklenme tarihi.

Sıralama seçenekleri:

- En yeni eklenenler.
- Malzeme adına göre.
- Malzeme kategorisine göre.

Filtreleme işlemlerini mobil BottomSheet ile gerçekleştir.

Filtreleri temizleme özelliği ekle.

Arama ve filtreleme yalnızca kullanıcının erişmeye yetkili olduğu görev kayıtlarında çalışmalıdır.

## 17. Malzeme kataloğu

Mevcut veritabanında malzeme kataloğu bulunup bulunmadığını incele.

Mevcut `kullanilan_malzemeler` tablosunu ve ilişkilerini ayrıntılı olarak değerlendir.

Bağımsız mobil uygulamanın çalışabilmesi için organizasyona bağlı yerel bir malzeme kataloğu gerekiyorsa uygun veri modelini öner.

Katalog aşağıdaki bilgileri desteklemelidir:

- Malzeme kimliği.
- Organizasyon kimliği.
- Malzeme kodu.
- Malzeme adı.
- Kategori.
- Ölçü birimi.
- Marka.
- Model.
- Seri numarası takibi gerekliliği.
- Aktiflik durumu.
- Varsa doğrulanmış stok bilgisi.

Katalog kimliklerini CRM kimlikleriyle karıştırma.

Sahte CRM kimliği oluşturma.

Teknisyene yeni katalog kaydı oluşturma veya katalog yönetme yetkisi verme.

## 18. Malzeme seçme penceresi

Malzeme Ekle işlemine basıldığında BottomSheet aç.

Başlık:

“Malzeme Seç”

Arama alanı:

“Malzeme adı veya stok kodu ara...”

Kategoriler mevcut katalog verilerinden gelmelidir.

Örnek kategoriler:

- Elektrik ve Elektronik.
- Mekanik Parçalar.
- Kapı Sistemleri.
- Güvenlik Bileşenleri.
- Sarf Malzemeleri.
- Diğer.

Her malzeme satırında:

- Malzeme adı.
- Malzeme kodu.
- Kategori.
- Ölçü birimi.
- Varsa doğrulanmış stok bilgisi.
- Seçim işlemi.

bulunmalıdır.

Aktif olmayan katalog kayıtları yeni kullanım için seçilememelidir.

Geçmiş görevlerde kullanılmış pasif katalog kayıtları geçmiş bilgilerin görüntülenmesini engellememelidir.

## 19. Malzeme kullanım formu

Malzeme seçildikten sonra aşağıdaki bilgileri içeren formu aç:

- Seçilen malzeme adı.
- Malzeme kodu.
- Kategori.
- Kullanılan miktar.
- Ölçü birimi.
- Kullanım açıklaması.
- İsteğe bağlı ilgili kontrol veya arıza kaydı.

Malzeme adı, kodu, kategorisi ve ölçü birimi katalogdan gelmeli ve kullanım formunda salt okunur olmalıdır.

Butonlar:

- Vazgeç.
- Malzemeyi Ekle.

Sunucu kaydı başarılı olmadan kullanıcıya kaydın tamamlandığını gösterme.

## 20. Miktar doğrulaması

Miktar girişinde artırma ve azaltma butonları ile klavye girişini destekle.

Aşağıdaki kuralları frontend ve backend seviyesinde uygula:

- Miktar sıfırdan büyük olmalıdır.
- Negatif miktar kabul edilmemelidir.
- Geçersiz sayısal değerler reddedilmelidir.
- Adet gibi bölünemeyen birimlerde tam sayı zorunlu olmalıdır.
- Metre, litre ve kilogram gibi uygun birimlerde ondalıklı miktarlar desteklenmelidir.
- Paket gibi birimlerin bölünebilirliği katalog kurallarıyla belirlenmelidir.
- Ölçü birimi istemci tarafından keyfî olarak değiştirilememelidir.

Backend miktar hesaplamalarında kayan nokta kaynaklı hassasiyet kaybını önleyecek uygun ondalık veri türü kullan.

Veritabanı hassasiyetini ve izin verilen üst sınırları geliştirme öncesi teknik değerlendirmede öner.

## 21. Kullanılan malzemeler listesi

Her malzeme kartında:

- Malzeme adı.
- Malzeme kodu.
- Kategori.
- Kullanılan miktar.
- Ölçü birimi.
- Kullanım açıklaması.
- Eklenme zamanı.
- Gerçek kayıt durumu.

gösterilmelidir.

Üç noktalı işlem menüsünde:

- Malzeme Bilgilerini Gör.
- Miktarı Düzenle.
- Açıklamayı Düzenle.
- Kaydı Sil.

işlemleri bulunmalıdır.

Yetkisiz veya düzenlemeye kapalı kayıtlarda değişiklik işlemleri kullanılamamalıdır.

## 22. Parça değişimi kayıt formu

“Parça Değişimi Ekle” başlıklı bir form geliştir.

Form aşağıdaki bölümlerden oluşmalıdır:

- Değiştirilen parça bilgileri.
- Eski parça bilgileri.
- Yeni parça bilgileri.
- Değişim nedeni.
- Eski parçanın işlem durumu.
- Parça fotoğrafları.

Parça değişimi kaydı ile kullanılan yeni malzeme kaydı arasındaki ilişki veritabanında açıkça kurulmalıdır.

İki kaydın oluşturulması sırasında tutarsız veya bağlantısız kayıt oluşmasını engelle.

## 23. Eski parça bilgileri

Aşağıdaki alanları destekle:

- Parça adı.
- Marka.
- Model.
- Seri numarası.
- Mevcut fiziksel durum.

Durum seçenekleri:

- Arızalı.
- Aşınmış.
- Hasarlı.
- Kullanım ömrü dolmuş.
- Diğer.

Seri numarası okunamıyorsa “Seri numarası okunamadı” seçeneği sun.

Okunamayan seri numarası yerine sahte seri numarası üretme.

Diğer seçeneğinin açıklama gerekliliğini iş kurallarında açıkça tanımla.

## 24. Yeni parça bilgileri

Yeni parça için aşağıdaki alanları destekle:

- Malzeme kataloğundan parça seçimi.
- Malzeme kodu.
- Marka.
- Model.
- Seri numarası.
- Miktar.
- Ölçü birimi.

Marka ve model bilgilerini mevcut katalogdan getir.

Seri numarası takibi gereken parçalarda yeni seri numarası zorunlu olmalıdır.

Birden fazla seri numaralı parçanın kullanılması durumunda her fiziksel parçanın ayrı seri numarasıyla izlenebilmesini sağlayacak veri modelini öner.

Bir seri numarasını birden fazla fiziksel parçayı temsil etmek için kullanma.

## 25. Seri numarası doğrulaması

Seri numarası doğrulaması backend seviyesinde gerçekleştirilmelidir.

Aşağıdaki durumları değerlendir:

- Zorunlu seri numarasının girilmemesi.
- Aynı işlem içinde tekrarlanan yeni seri numarası.
- Aynı parçanın birden fazla kez kaydedilmesi.
- Geçmiş parça değişimlerinde bulunan seri numaraları.
- Organizasyonlar arası veri izolasyonu.
- Sökülüp daha sonra yeniden takılan parçaların geçmişi.

Seri numarası benzersizliğinin organizasyon, üretici, model veya aktif montaj ilişkisi açısından nasıl uygulanacağını geliştirme öncesinde öner.

Geçmişte kullanılan bir seri numarasını hiçbir koşulda tekrar kullanılamaz hale getiren hatalı bir genel kısıt oluşturma.

Kesin seri numarası iş kuralları için kullanıcı onayı al.

## 26. Parça değişim nedeni

Parça değişim nedeni zorunlu olmalıdır.

Yer tutucu:

“Parçanın neden değiştirildiğini açıklayınız...”

Yalnızca boşluk içeren değerleri geçerli kabul etme.

Parça değişimi kaydı oluşturulması, ilgili arızanın giderildiği veya asansörün güvenli olduğu anlamına gelmemelidir.

Mevcut bakım, arıza ve güvenlik değerlendirmesi kurallarını koru.

## 27. Eski parçanın işlem durumu

Aşağıdaki seçenekleri destekle:

- Depoya teslim edilecek.
- İncelemeye gönderilecek.
- İade edilecek.
- Yetkili değerlendirmesi bekleniyor.
- Diğer.

Bu alan yalnızca teknisyenin bildirdiği işlem durumunu saklamalıdır.

Bu seçim sonucunda otomatik stok girişi, iade, imha veya satın alma işlemi oluşturma.

## 28. Parça fotoğrafları

Aşağıdaki fotoğraf ilişkilendirme alanlarını oluştur:

- Eski Parça Fotoğrafı.
- Yeni Parça Fotoğrafı.

PDD-013 kapsamında geliştirilen Fotoğraf ve Belge Yönetimi altyapısını kullan.

Ayrı ve tekrarlanan bir dosya depolama sistemi oluşturma.

Fotoğraf bağlantılarında:

- Aynı organizasyon.
- Aynı görev.
- Geçerli fotoğraf kaydı.
- Kullanıcı erişim yetkisi.
- Fotoğrafın silinmemiş olması.

kontrollerini backend seviyesinde gerçekleştir.

Bir parça değişimi kaydının kaldırılması, göreve ait fotoğrafın fiziksel olarak otomatik silinmesine neden olmamalıdır.

Fotoğraf zorunluluğu konusunda mevcut güvenlik ve kanıt kurallarını koru. Yeni bir zorunluluk gerekiyorsa kullanıcı onayı al.

## 29. Değiştirilen parçalar listesi

Parça değişimi kartında:

- Parça adı.
- Malzeme kodu.
- Kategori.
- Değiştirilen miktar.
- İşlem zamanı.
- Kayıt durumu.
- Eski parça bilgileri.
- Yeni parça bilgileri.
- Değişim nedeni.
- Eski parçanın işlem durumu.

gösterilmelidir.

Eski ve yeni parça bilgileri görsel olarak birbirinden ayrılmalıdır.

Dar ekranlarda bilgileri alt alta yerleştir.

Kart üzerinde parça bilgilerini ve ilişkili fotoğrafları görüntüleme işlemleri bulunmalıdır.

## 30. Düzenleme ve tekrarlanan kayıtlar

Teknisyen yetkisi dahilindeki malzeme miktarını ve açıklamasını düzenleyebilmelidir.

Parça değişimi düzenlemesinde ilişkili malzeme kullanım kaydıyla tutarlılığı koru.

Aynı katalog malzemesi tekrar seçildiğinde kullanıcıya mevcut kayıt bulunduğunu bildir.

Ayrı kullanım kaydı oluşturma veya mevcut kayıtla birleştirme davranışı için açık iş kuralı öner.

Farklı kontrol maddeleri, kullanım amaçları veya seri numaralarıyla ilişkili kayıtları otomatik olarak birleştirme.

Ağ hatası veya çift tıklama nedeniyle aynı isteğin tekrar gönderilmesi sonucunda yanlışlıkla çift kayıt oluşmasını engelle.

## 31. Ek malzeme ihtiyacı

“Ek Malzeme İhtiyacı” başlıklı açılabilir kart oluştur.

Soru:

“Görevin devamı için ek malzeme gerekiyor mu?”

Seçenekler:

- Evet.
- Hayır.

Evet seçildiğinde aşağıdaki alanları göster:

- İhtiyaç duyulan malzeme.
- Talep edilen miktar.
- Ölçü birimi.
- İhtiyaç nedeni.
- Önerilen öncelik.
- Ek açıklama.

Öncelikler:

- Normal.
- Yüksek.
- Acil.

“Malzeme İhtiyacını Kaydet” butonu gerçek backend kaydı oluşturmalıdır.

Bir görev için birden fazla malzeme ihtiyacının kaydedilmesini destekleyecek veri modelini değerlendir.

Malzeme ihtiyacı ile gerçekleşmiş malzeme kullanımını birbirine karıştırma.

İhtiyaç bildirimleri kullanılan miktar istatistiklerine dahil edilmemelidir.

İhtiyaç bildirimi otomatik satın alma siparişi, stok transferi veya yönetici onayı oluşturmamalıdır.

## 32. Stok bilgisi kuralları

Mobil uygulama şu aşamada CRM'den bağımsız çalışmaktadır.

CRM'e canlı stok sorgusu gönderme.

CRM entegrasyonu gerçekleştirme.

Doğrulanmış stok bilgisi bulunmadığında:

“Stok bilgisi alınamadı”

ifadesini göster.

Sahte stok miktarı veya sahte stok senkronizasyon durumu oluşturma.

Doğrulanmış stok bilgisi mevcutsa:

- Stokta mevcut.
- Düşük stok.
- Stokta bulunmuyor.
- Stok bilgisi alınamadı.

durumları desteklenebilir.

Gerçekleşen malzeme kullanımı ile stok hareketini ayrı işlemler olarak ele al.

Stok miktarını aşan gerçekleşmiş kullanım kaydının nasıl değerlendirileceğini geliştirme öncesinde kullanıcıya öner.

Malzeme kaydı oluşturulduğunda otomatik stok düşme işlemi gerçekleştirme.

## 33. Silme ve işlem geçmişi

Malzeme veya parça değişimi kaydı silinmeden önce kullanıcıdan onay al.

Başlık:

“Malzeme Kaydını Sil”

İlişkili parça değişimi, kullanım kaydı ve fotoğraf bağlantıları varsa silme işleminin etkilerini açıkça göster.

Mantıksal silme ve işlem geçmişi yaklaşımını mevcut proje kurallarıyla uyumlu şekilde değerlendir.

Silme sırasında:

- Organizasyon izolasyonu.
- Görev ataması.
- Görev düzenlenebilirliği.
- İlişkili kayıtların tutarlılığı.
- İşlem geçmişinin korunması.

kontrollerini gerçekleştir.

Göreve ait diğer fotoğraf ve belgeleri otomatik silme.

## 34. Yetkilendirme

Mevcut PDD-011, PDD-012-B ve PDD-013 yetkilendirme kararlarını koru.

| İşlem | FIELD_PERSONNEL | COMPANY_ADMIN |
|---|---|---|
| Kendisine atanmış bakım görevinde malzeme yönetimi | İzinli | Mevcut bakım yetkisine göre yasak |
| Kendisine atanmış arıza görevinde malzeme yönetimi | İzinli | İzinli |
| Kendisine atanmış servis görevinde malzeme yönetimi | İzinli | İzinli |
| Başka personelin görev kayıtlarını değiştirme | Yasak | Yasak |
| Başka organizasyonun kayıtlarına erişme | Yasak | Yasak |
| Düzenlemeye kapalı görevde kayıt değiştirme | Yasak | Yasak |
| Stok ve depo yönetimi | Yasak | Bu modül kapsamında yok |

Mevcut yönetici görüntüleme yetkilerini koru.

Bu modül nedeniyle yeni yönetici yetkisi oluşturma.

Yetki değişikliği gerekiyorsa kodlamadan önce kullanıcı onayı al.

## 35. Organizasyon izolasyonu

Bütün API işlemlerinde organizasyon kimliğini doğrulanmış oturum üzerinden belirle.

İstemciden gelen organizasyon kimliğine güvenme.

Aşağıdaki kayıtların aynı organizasyona ve ilgili göreve ait olduğunu doğrula:

- Malzeme kataloğu.
- Malzeme kullanım kaydı.
- Parça değişimi kaydı.
- Kontrol maddesi veya kontrol cevabı.
- Arıza kaydı.
- Fotoğraf kaydı.
- Ek malzeme ihtiyacı.

ID değiştirme yoluyla başka organizasyonun verilerine erişilmesini engelle.

Mümkün olan durumlarda veritabanı ilişkileri ve kısıtlarıyla izolasyonu destekle.

## 36. Backend mimarisi

Mevcut katmanlı mimariye uygun olarak gerekli:

- Controller.
- Service.
- Service implementation.
- Repository.
- Entity.
- DTO.
- Mapper.
- Validation.
- Exception handling.

bileşenlerini oluştur.

Mevcut ortak görev yetkilendirme mekanizmalarını yeniden kullan.

İş kurallarını yalnızca controller veya Flutter katmanında uygulama.

Backend doğrulamaları esas alınmalıdır.

Birbiriyle ilişkili kullanım ve parça değişimi işlemlerinde transaction bütünlüğünü sağla.

Eşzamanlı düzenleme ve çift kayıt risklerini değerlendir.

## 37. Backend API tasarımı

Mevcut API isimlendirmesine uygun olmak koşuluyla aşağıdaki endpoint yapısını değerlendir:

- `GET /api/tasks/{taskId}/materials`
- `GET /api/tasks/{taskId}/materials/catalog`
- `POST /api/tasks/{taskId}/materials`
- `PUT /api/tasks/{taskId}/materials/{materialId}`
- `DELETE /api/tasks/{taskId}/materials/{materialId}`
- `PUT /api/tasks/{taskId}/materials/usage-status`
- `GET /api/tasks/{taskId}/part-replacements`
- `POST /api/tasks/{taskId}/part-replacements`
- `PUT /api/tasks/{taskId}/part-replacements/{replacementId}`
- `DELETE /api/tasks/{taskId}/part-replacements/{replacementId}`
- `GET /api/tasks/{taskId}/material-needs`
- `POST /api/tasks/{taskId}/material-needs`
- `PUT /api/tasks/{taskId}/material-needs/{needId}`
- `DELETE /api/tasks/{taskId}/material-needs/{needId}`

Bunlar önerilen endpointlerdir.

Mevcut API mimarisini inceleyerek nihai sözleşmeyi geliştirme öncesi raporda belirt.

Her endpoint için:

- İstek modeli.
- Yanıt modeli.
- Yetki gereksinimi.
- Doğrulama kuralları.
- HTTP durum kodları.
- Hata yanıtları.
- Transaction davranışı.

dokümante edilmelidir.

## 38. Veritabanı tasarımı

Mevcut `kullanilan_malzemeler` tablosunu ayrıntılı incele.

Mevcut kayıtları koru.

Aşağıdaki kavramsal veri yapılarına ihtiyaç olup olmadığını değerlendir:

- Malzeme kataloğu.
- Göreve bağlı malzeme kullanımları.
- Parça değişimleri.
- Seri numaralı parça kayıtları.
- Parça fotoğraf ilişkileri.
- Görev malzeme kullanım durumu.
- Ek malzeme ihtiyaçları.
- Malzeme işlem geçmişi.

Gereksiz tablo oluşturma.

Mevcut tabloların genişletilmesi veya yeni tablolar oluşturulması seçeneklerini karşılaştır.

Aşağıdaki özellikleri veri modelinde değerlendir:

- Primary key.
- Foreign key.
- Unique constraint.
- Check constraint.
- Organizasyon izolasyonu.
- Miktar hassasiyeti.
- Mantıksal silme.
- Oluşturma ve güncelleme zamanı.
- İşlemi gerçekleştiren kullanıcı.
- Eşzamanlı güncelleme kontrolü.
- İstek tekrarlarını önleme.

Nihai tablo tasarımı için kodlamadan önce kullanıcı onayı al.

## 39. Flyway migration

Mevcut son migration sürümünü doğrula.

PDD-013 kapsamında V6 uygulanmışsa bu modül için V7 migration oluşturulmasını değerlendir.

Önerilen dosya adı:

`V7__material_and_part_management.sql`

Mevcut migration sıralaması farklıysa gerçek sırayı kullan.

Önceki migration dosyalarını değiştirme.

Veritabanını sıfırlama.

Mevcut kayıtları silme.

Migration işlemini önce izole PostgreSQL ortamında doğrula.

Başarılı doğrulamadan sonra yerel mobil veritabanına uygula.

Migration öncesi ve sonrası tablo, constraint, index ve veri bütünlüğü durumunu raporla.

## 40. Flutter durum yönetimi

Mevcut provider ve repository mimarisini kullan.

Aşağıdaki durumları destekle:

- İlk yükleme.
- Veri yükleniyor.
- Veri başarıyla yüklendi.
- Boş liste.
- Arama sonucu bulunamadı.
- Kaydedilmemiş değişiklikler.
- Kaydediliyor.
- Kayıt başarılı.
- Kayıt başarısız.
- Yetki hatası.
- Oturum süresi dolması.
- Bağlantı hatası.
- Eşzamanlı değişiklik çakışması.

Başarısız sunucu işlemlerini başarılı olarak gösterme.

## 41. Boş ekran durumları

Malzeme kaydı yoksa:

“Henüz malzeme eklenmedi.”

Parça değişimi yoksa:

“Henüz parça değişimi kaydedilmedi.”

Malzeme kullanılmadığı belirtilmişse:

“Bu görevde malzeme kullanılmadı.”

Arama sonucu yoksa:

“Aramanıza uygun malzeme bulunamadı.”

Uygun işlem butonlarını yalnızca yetkili ve düzenlenebilir durumlarda göster.

## 42. Kayıt durumu ve hata mesajları

Aşağıdaki kayıt durumlarını destekle:

- Tüm değişiklikler kaydedildi.
- Kaydedilmemiş değişiklikler var.
- Kaydediliyor...
- Kaydetme başarısız oldu.

Son kayıt zamanını gerçek başarılı kayıt işleminden üret.

Örnek hata mesajları:

- Lütfen bir malzeme seçiniz.
- Miktar sıfırdan büyük olmalıdır.
- Lütfen geçerli bir miktar giriniz.
- Parça değişim nedenini açıklayınız.
- Seri numarası zorunludur.
- Bu seri numarası daha önce kaydedilmiş.
- Malzeme bilgileri kaydedilemedi. Tekrar deneyiniz.

Hata mesajlarında teknik stack trace, SQL sorgusu, token veya gizli sistem bilgisi gösterme.

## 43. Bilgilendirme kartı

Başlık:

“Göreve Ait Malzeme Kayıtları”

Açıklama:

“Eklediğiniz malzeme ve parça değişim kayıtları ilgili görevle ilişkilendirilir ve servis raporuna dahil edilir.”

Alt açıklama:

“Yalnızca görev sırasında gerçekten kullanılan malzemeleri ve değiştirilen parçaları kaydediniz.”

Mevcut bilgilendirme kartı bileşenini yeniden kullan.

Servis raporunun henüz oluşturulmadığı aşamada gerçek PDF raporu üretilmiş gibi davranma.

## 44. Kaydet ve Göreve Dön

Ekranın alt kısmında sabit işlem alanı oluştur.

Aktif kayıtlardan hesaplanan malzeme ve parça özetini göster.

Ana buton:

“Kaydet ve Göreve Dön”

Bu işlem:

- Bekleyen değişiklikleri doğrulamalıdır.
- Kayıt işlemlerinin tamamlanmasını beklemelidir.
- Başarısız kayıt varsa kullanıcıyı ekrandan çıkarmamalıdır.
- Geldiği bakım veya arıza ve servis ekranına dönmelidir.
- Önceki ekranın güncel malzeme özetini yenilemelidir.
- Önceki form verilerini korumalıdır.
- Müdahale veya bakım başlangıç zamanını değiştirmemelidir.
- Görevi tamamlamamalıdır.
- Yönetici onayına göndermemelidir.

## 45. Kaydedilmemiş değişiklikler

Kullanıcı kaydedilmemiş değişikliklerle ekrandan ayrılmak istediğinde uyarı göster.

Seçenekler:

- İşleme Dön.
- Kaydet ve Çık.
- Kaydetmeden Çık.

Android geri tuşu, AppBar geri oku ve alt navigasyon geçişlerinde bu davranışı koru.

Kaydetmeden Çık işlemi daha önce başarıyla sunucuya kaydedilmiş kayıtları silmemelidir.

Kaydet ve Çık başarısız olursa mevcut ekranda kal.

## 46. Alt navigasyon ve responsive tasarım

Mevcut beş sekmeli navigasyonu koru:

1. Ana Sayfa.
2. Görevler.
3. Takvim.
4. Müşteriler.
5. Ayarlar.

Görevler sekmesi aktif olmalıdır.

Yeni Stok veya Malzemeler ana navigasyon sekmesi ekleme.

390 × 844 referans ekran boyutunu dikkate al.

Farklı Android ekran boyutlarında taşma olmamalıdır.

Dokunulabilir alanlar en az 48 × 48 mantıksal piksel olmalıdır.

Klavye açıldığında form alanları erişilebilir kalmalıdır.

Mevcut Flutter widget ve tema bileşenlerini yeniden kullan.

iOS için gereksiz platforma özel geliştirme veya cihaz testi yapma. Platform bağımsız Flutter bileşenlerini koru.

## 47. Önceki ekranlarla entegrasyon

Bakım İşlemi ve Arıza ve Servis İşlemi ekranlarındaki malzeme bölümlerini incele.

Mevcut özet kartlarını ortak Malzeme ve Parçalar ekranına bağla.

Kullanıcı malzeme ekranından döndüğünde:

- Malzeme çeşidi.
- Ölçü birimine göre kullanılan miktarlar.
- Parça değişimi sayısı.
- Malzeme kullanım durumu.
- Varsa ek malzeme ihtiyacı.

bilgileri güncellenmelidir.

Önceki ekranlardaki kontrol listesi cevaplarını, teşhis bilgilerini, müdahale açıklamalarını, notları ve kaydedilmemiş form durumunu kaybetme.

Fotoğraf ve Belge Yönetimi entegrasyonunu koru.

## 48. Yerel test verileri

Manuel doğrulama için mevcut test organizasyonu kapsamında örnek malzeme kataloğu oluşturulmasını değerlendir.

Örnek malzemeler:

| Malzeme | Kod | Birim |
|---|---|---|
| Kapı Fotosel Sensörü | MLZ-0018 | Adet |
| Bağlantı Konnektörü | MLZ-0024 | Adet |
| Kapı Kontak Anahtarı | MLZ-0031 | Adet |
| Asansör Rölesi | MLZ-0042 | Adet |
| Yağlama Malzemesi | MLZ-0056 | Litre |
| Bağlantı Kablosu | MLZ-0063 | Metre |

Yerel test görevi için `PDD-014-TEST` gibi açık bir test tanımlayıcısı kullan.

Gerekirse bakım ve arıza için ayrı test görevleri oluştur.

Mevcut PDD-011, PDD-012 ve PDD-013 test kayıtlarını koru.

Test verileri:

- Yalnızca yerel geliştirme amacıyla oluşturulmalıdır.
- Tekrar çalıştırıldığında çoğalmamalıdır.
- Üretim ortamına otomatik yüklenmemelidir.
- Gerçek stok bilgisi olarak sunulmamalıdır.
- CRM veritabanına yazılmamalıdır.

## 49. Backend testleri

Mevcut backend testlerine ek olarak aşağıdaki senaryoları doğrula:

1. Yetkili kullanıcının malzeme kataloğunu görüntülemesi.
2. Başka organizasyonun kataloğuna erişimin engellenmesi.
3. Geçerli malzeme ekleme.
4. Sıfır miktarın reddedilmesi.
5. Negatif miktarın reddedilmesi.
6. Adet biriminde ondalıklı miktarın reddedilmesi.
7. Metre veya litre biriminde geçerli ondalıklı miktar.
8. Ölçü birimi manipülasyonunun engellenmesi.
9. Pasif katalog malzemesinin yeni kayıtta reddedilmesi.
10. Malzeme miktarının güncellenmesi.
11. Malzeme açıklamasının güncellenmesi.
12. Malzeme kaydının kaldırılması.
13. Geçerli parça değişimi oluşturma.
14. Zorunlu değişim nedeninin eksik olması.
15. Zorunlu seri numarasının eksik olması.
16. Onaylanan seri numarası tekrar kurallarının uygulanması.
17. Parça değişimi ve kullanım kaydının transaction bütünlüğü.
18. Parça değişimi miktarının çift sayılmaması.
19. Farklı ölçü birimlerinin ayrı hesaplanması.
20. Malzeme kullanılmadı durumunun kaydedilmesi.
21. Mevcut kayıtlarla Hayır seçiminin çelişmesinin engellenmesi.
22. Hayır durumunda yeni malzeme eklenmesinin engellenmesi.
23. Ek malzeme ihtiyacının kaydedilmesi.
24. İhtiyaç kaydının kullanım toplamına dahil edilmemesi.
25. Başka personelin görevinde kayıt değişikliğinin engellenmesi.
26. Başka organizasyonun görevinde kayıt değişikliğinin engellenmesi.
27. Düzenlemeye kapalı görevde değişikliklerin engellenmesi.
28. Yöneticiye atanmış arıza görevinde izinli işlem.
29. Yöneticiye atanmış servis görevinde izinli işlem.
30. Mevcut kurala göre yöneticinin bakım işlemi yetkisinin genişletilmemesi.
31. Geçerli parça fotoğrafı ilişkilendirme.
32. Başka görevin fotoğrafını ilişkilendirme girişiminin engellenmesi.
33. Başka organizasyonun fotoğrafını ilişkilendirme girişiminin engellenmesi.
34. Parça değişimi kaldırıldığında diğer görev fotoğraflarının korunması.
35. Yinelenen isteklerin çift kayıt oluşturmaması.
36. Eşzamanlı güncelleme çakışmasının güvenli yönetilmesi.
37. Silinmiş kayıtların istatistiklere dahil edilmemesi.
38. İşlem geçmişinin korunması.
39. Malzeme kullanımının stok hareketi oluşturmaması.
40. Parça değişiminin görevin güvenlik değerlendirmesini otomatik değiştirmemesi.

Mevcut giriş, görev, bakım, arıza ve fotoğraf modüllerinin regresyon testlerini çalıştır.

Test sayısını yapay olarak artırmak için anlamsız testler oluşturma.

## 50. Flutter testleri

Aşağıdaki senaryolar için anlamlı unit ve widget testleri geliştir:

- Ekranın yüklenmesi.
- Gerçek görev bilgilerinin gösterilmesi.
- Malzeme istatistiklerinin hesaplanması.
- Farklı ölçü birimlerinin ayrı gösterilmesi.
- Malzeme seçme penceresi.
- Arama ve filtreleme.
- Miktar artırma ve azaltma.
- Geçersiz miktar doğrulaması.
- Malzeme ekleme.
- Malzeme düzenleme.
- Silme onayı.
- Parça değişimi formu.
- Zorunlu seri numarası doğrulaması.
- Değişim nedeni doğrulaması.
- Malzeme kullanılmadı seçimi.
- Mevcut kayıtların korunması.
- Ek malzeme ihtiyacı formu.
- Boş ekran durumları.
- Yükleme durumları.
- Backend hata durumları.
- Yetkisiz işlemlerin devre dışı bırakılması.
- Kaydedilmemiş değişiklik uyarısı.
- Kaydetme başarısızlığında ekranda kalma.
- Göreve dönme.
- Önceki form durumunun korunması.
- Küçük ekran ve klavye açılması durumlarında taşma kontrolü.
- Mevcut navigasyonun korunması.

`flutter test` ve `flutter analyze` çalıştır.

Mevcut testleri silerek veya doğrulamalarını zayıflatarak başarılı sonuç elde etme.

## 51. PDD modül dokümantasyonu

Aşağıdaki dizini oluştur:

`docs/modules/material-management/`

Aşağıdaki belgeleri hazırla:

1. `01-material-management-overview.md`
2. `02-material-management-requirements.md`
3. `03-material-management-business-rules.md`
4. `04-material-management-api-contract.md`
5. `05-material-management-database-mapping.md`
6. `06-material-management-test-results.md`
7. `07-material-management-design-decisions.md`

Belgelerde aşağıdaki bilgileri ayrıntılı olarak açıkla:

- Modül amacı.
- Kapsam.
- Mimari.
- Fonksiyonel gereksinimler.
- İş kuralları.
- Yetkilendirme matrisi.
- API sözleşmeleri.
- Veritabanı ilişkileri.
- Flutter ekran bileşenleri.
- Test senaryoları.
- Gerçek test sonuçları.
- Teknik kararlar.
- Bilinen sınırlılıklar.
- Manuel kabul adımları.

## 52. Genel proje dokümantasyonu

Gerekli olduğu ölçüde mevcut:

- README.
- ERD.
- Veri sözlüğü.
- Migration belgeleri.
- API belgeleri.
- Navigasyon mimarisi.
- Gereksinim izlenebilirlik matrisi.
- Prompt indeksi.

dosyalarını güncelle.

Yeni gereksinimleri mevcut gereksinim numaralandırma sistemine uygun şekilde ekle.

Mevcut gereksinim kimliklerini değiştirme.

Her gereksinimin ilgili ekran, backend bileşeni, veritabanı tablosu ve test senaryosuyla ilişkisini göster.

## 53. CRM bağımsızlığı

Mobil uygulama bağımsız geliştirilmeye devam edecektir.

Aşağıdaki işlemleri kesinlikle gerçekleştirme:

- CRM backend kodunu değiştirme.
- CRM frontend kodunu değiştirme.
- CRM veritabanına bağlanma.
- CRM veritabanına kayıt ekleme.
- CRM stok API'sine istek gönderme.
- CRM entegrasyonunu aktif etme.
- Sahte CRM senkronizasyon kaydı oluşturma.

Gelecekteki entegrasyonu engellemeyecek bir veri modeli oluştur ancak bu aşamada entegrasyonu gerçekleştirme.

## 54. Güvenlik ve süreç yönetimi

Gizli anahtarları, parolaları, JWT tokenlarını ve yerel yapılandırma bilgilerini kaynak koda veya PDD belgelerine ekleme.

Test öncesinde 8082 portunu kontrol et.

Yalnızca kendi başlattığın geçici backend, Maven, Java ve izole PostgreSQL süreçlerini takip et.

Testler tamamlandığında veya başarısız olduğunda kendi başlattığın geçici süreçleri kapat.

Kullanıcının mevcut süreçlerini veya ana PostgreSQL hizmetini kapatma.

Android emülatörünü otomatik başlatma.

Emülatörde otomatik giriş yapma.

Klavye, dokunma veya fare otomasyonu gerçekleştirme.

Selenium, Appium veya cihaz üzerinde otomatik E2E testi çalıştırma.

Cihaz üzerindeki manuel kabul kullanıcı tarafından gerçekleştirilecektir.

## 55. Git işlemleri

Bu aşamada:

- Git commit yapma.
- Git push yapma.
- Branch değiştirme.
- Kullanıcının değişikliklerini silme.
- Git reset veya clean gibi veri kaybına neden olabilecek işlemler gerçekleştirme.

Geliştirme tamamlandıktan sonra kullanıcı manuel olarak ekranı kontrol edecektir.

## 56. Geliştirme öncesi zorunlu karar aşaması

Bu promptu arşivledikten ve mevcut sistemi inceledikten sonra doğrudan kodlamaya başlama.

Aşağıdaki konularda teknik değerlendirme hazırla:

1. Mevcut `kullanilan_malzemeler` tablosunun nasıl kullanılacağı.
2. Yerel malzeme kataloğunun veri modeli.
3. Yeni tablo ve kolon ihtiyaçları.
4. Parça değişimi ile malzeme kullanım kaydının ilişkisi.
5. Seri numarası benzersizlik ve geçmiş kuralları.
6. Birden fazla seri numaralı parça kullanımının veri modeli.
7. Miktar hassasiyeti ve üst sınırları.
8. Aynı malzemenin tekrar eklenmesi durumunda birleştirme veya ayrı kayıt davranışı.
9. Malzeme kullanılmadı seçiminin mevcut kayıtlarla ilişkisi.
10. Parça değişimi kaldırıldığında kullanım ve fotoğraf ilişkilerinin davranışı.
11. Ek malzeme ihtiyacı veri modeli.
12. Stok bilgisi bulunmadığında uygulanacak davranış.
13. Kayıtların anlık veya toplu kaydedilme yaklaşımı.
14. Eşzamanlı düzenleme ve idempotency yaklaşımı.
15. PDD-013 fotoğraf altyapısıyla entegrasyon.
16. Mevcut rol yetkilerinin korunması.
17. Flyway migration sürümü.
18. Önerilen backend API sözleşmesi.
19. Varsa yeni bağımlılık ihtiyaçları.
20. Mevcut bakım ve arıza hazırlık kurallarına olası etkiler.

Her konu için:

- Mevcut durum.
- Önerilen çözüm.
- Gerekçe.
- Alternatifler.
- Olası riskler.
- Kullanıcı onayı gerektiren kararlar.

bilgilerini belirt.

Kullanıcı onayı gelene kadar kodlama, migration ve bağımlılık kurulumu yapma.

Kullanıcı tarafından verilen onayı PDD-014-A olarak ayrı bir Markdown dosyasında arşivle.

## 57. Geliştirme tamamlanma raporu

Kullanıcı onayından sonra geliştirmeyi tamamladığında aşağıdaki başlıklarla sonuç raporu sun:

1. PDD prompt arşivleme durumu.
2. SHA-256 doğrulaması.
3. Tamamlanan işlevler.
4. Oluşturulan dosyalar.
5. Güncellenen dosyalar.
6. Backend API endpointleri.
7. Veritabanı değişiklikleri.
8. Flyway migration sonucu.
9. Uygulanan iş kuralları.
10. Malzeme ve parça değişimi ilişki modeli.
11. Seri numarası doğrulama sonuçları.
12. Miktar ve ölçü birimi doğrulamaları.
13. Ek malzeme ihtiyacı işlemleri.
14. Fotoğraf modülü entegrasyonu.
15. Yetkilendirme ve organizasyon izolasyonu.
16. Backend test sonuçları.
17. Flutter test sonuçları.
18. Flutter analyze sonucu.
19. Regresyon testleri.
20. Stitch görseline uyum.
21. PDD dokümantasyonu.
22. Yerel test verileri.
23. Bilinen sınırlılıklar.
24. Sonraki aşamaya bırakılan işlemler.
25. Süreç ve port kontrolü.
26. Manuel doğrulama adımları.
27. PDD-014 tamamlanma durumu.

Gerçekleştirilmeyen işlemleri tamamlanmış gibi raporlama.

Test edilmeyen senaryoları başarılı olarak gösterme.

Cihaz üzerinde manuel kabul yapılmadıysa bunu açıkça belirt.

Geliştirme tamamlandığında dur ve kullanıcının manuel kabulünü bekle.

Başka bir ekranın geliştirilmesine geçme.