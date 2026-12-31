# PDD-015 – Önceki Modüllerin Durum Doğrulaması ve Eksik Geliştirmelerin Tamamlanması

## 1. Proje bağlamı

ELEVORA Mobile projesinin geliştirilmesine kaldığımız yerden devam ediyoruz.

Proje dizini:

`C:\Mobil\ELEVORA Mobile`

Önceki oturumda PDD-013 ve PDD-014 geliştirme promptları hazırlanmış ve arşivlenmiştir. Ancak ilgili modüllerin geliştirilmesinin tamamlandığı doğrulanmamıştır.

Bu çalışmanın amacı yeni bir ekran tasarlamak değil, önceki iki modülde eksik kalan bütün geliştirmeleri tamamlamaktır.

## 2. PDD arşivleme

Herhangi bir geliştirmeye başlamadan önce bu promptu eksiksiz ve değiştirmeden aşağıdaki dosyaya kaydet:

`prompts/Rules/015-pending-module-completion.md`

Prompt indeksini güncelle.

Kaynak prompt ile arşivlenen promptun SHA-256 eşleşmesini doğrula.

Önceki promptları değiştirme, silme veya yeniden yazma.

## 3. Mevcut promptların okunması

Aşağıdaki dosyaları baştan sona eksiksiz oku:

- `prompts/Modules/Documents/013-photo-and-document-management.md`
- `prompts/Modules/Materials/014-material-and-part-management.md`

Varsa bu promptlara ait A, B, R01 ve V01 ek karar ve doğrulama belgelerini de oku.

Önceki geliştirme promptlarındaki gereksinimler geçerliliğini korumaktadır.

Kullanıcı tarafından daha önce verilen Stitch görsellerini, mevcut erişilebilir tasarım referanslarını ve ilgili tasarım kararlarını kullan.

Stitch promptları daha sonra kullanıcı tarafından ayrıca eklenecektir. Bunları tahmin ederek oluşturma.

## 4. Mevcut durumun doğrulanması

Frontend, backend, veritabanı, migration dosyaları, testler ve dokümantasyonu incele.

Her iki modül için aşağıdaki durumları ayrı ayrı belirle:

- Tamamlanan gereksinimler.
- Kısmen tamamlanan gereksinimler.
- Hiç geliştirilmeyen gereksinimler.
- Eksik backend endpointleri.
- Eksik frontend ekranları.
- Eksik veritabanı tabloları ve kolonları.
- Eksik migration işlemleri.
- Eksik yetkilendirme kontrolleri.
- Eksik iş kuralları.
- Eksik testler.
- Eksik PDD belgeleri.
- Önceki ekranlarla eksik entegrasyonlar.

Yalnızca prompt dosyasının oluşturulmuş olmasını modülün tamamlanması olarak kabul etme.

Mevcut çalışan kodları gereksiz yere yeniden yazma.

## 5. PDD-013 teknik kararlarının onaylanması

Daha önce sunduğun PDD-013 teknik değerlendirmesindeki aşağıdaki kararları onaylıyorum:

1. Mevcut `saha_fotograflari` tablosunun korunarak genişletilmesi.
2. Belgeler için ayrı `saha_belgeleri` tablosunun oluşturulması.
3. Fotoğraf ve belgelerin ortak servis altyapısıyla yönetilmesi.
4. Dosyaların proje dizini dışında, backend tarafından yönetilen özel depolama alanında saklanması.
5. Gelecekte nesne depolama sistemine geçilebilecek bir depolama arayüzünün oluşturulması.
6. Dosyaların kullanıcı onayından sonra ayrı ayrı sunucuya kaydedilmesi.
7. Mantıksal silme ve işlem geçmişinin korunması.
8. Silinen fiziksel dosyalar için 30 günlük saklama süresi.
9. Zorunlu son kanıtın silinmesinin engellenmesi.
10. Mevcut rol ve organizasyon yetkilerinin korunması.
11. V6 migration işleminin önce izole PostgreSQL ortamında doğrulanması.
12. `image_picker`, `file_picker` ve Apache PDFBox bağımlılıklarının uyumluluk kontrolünden sonra kullanılması.

Onaylanan dosya sınırları:

| Özellik | Sınır |
|---|---|
| Fotoğraf biçimleri | JPG, JPEG, PNG |
| Belge biçimi | PDF |
| Dosya başına boyut | 10 MiB |
| Görev başına fotoğraf | 50 |
| Görev başına belge | 20 |
| Görev başına toplam boyut | 250 MiB |
| Organizasyon başına kota | 10 GiB |
| Silinen dosya saklama süresi | 30 gün |

Bu sınırlar merkezi backend yapılandırmasından yönetilmelidir.

Bu onayları ayrıca PDD-013-A karar belgesinde arşivle. Mevcut bir PDD-013-A dosyası varsa üzerine yazma; yeni kararları ayrı bir ek karar belgesinde sakla.

## 6. Dosya güvenliği ve gizlilik

PDD-013 kapsamında aşağıdaki güvenlik kurallarını uygula:

- Dosya uzantısı, MIME türü, dosya imzası ve içerik yapısını doğrula.
- Dosya isimleri üzerinden dizin dışına erişim saldırılarını engelle.
- Dosyaları herkese açık statik kaynak dizinlerinde saklama.
- Dosya görüntüleme ve indirme işlemlerinde backend yetkilendirmesi uygula.
- Organizasyonlar arası dosya erişimini engelle.
- Dosya boyutu ve kota kontrollerini eşzamanlı yüklemelerde de güvenli şekilde uygula.
- Başarısız yüklemelerden kalan geçici dosyaları temizle.
- Orijinal dosya bütünlüğünü SHA-256 ile doğrula.
- EXIF ve GPS bilgilerini ayrıca veritabanına çıkarma.
- Orijinal dosyanın konum bilgisi içerebileceğini kullanıcıya bildir.
- Orijinal dosya ile önizleme dosyasını birbirinden ayır. Önizlemelerde gereksiz EXIF ve GPS bilgilerini kaldır.
- Mantıksal olarak silinen dosyaları normal kullanıcı erişimine kapat.
- Fiziksel temizleme işlemlerini saklama süresine uygun gerçekleştir ve işlem geçmişini koru.
- Zararlı yazılım taraması yapılmıyorsa yapılmış gibi raporlama.

## 7. Birinci geliştirme aşaması: PDD-013

Öncelikle Fotoğraf ve Belge Yönetimi modülünü tamamla.

Arşivlenen PDD-013 promptundaki bütün gereksinimleri esas al.

Özellikle aşağıdaki işlemlerin gerçek anlamda çalıştığını doğrula:

- Kamera ile fotoğraf çekme.
- Galeriden fotoğraf seçme.
- Çoklu fotoğraf seçme.
- PDF belge seçme.
- Dosya yükleme.
- Fotoğraf görüntüleme.
- PDF görüntüleme.
- Kategori ve açıklama yönetimi.
- Kontrol maddesi ilişkilendirme.
- Arama ve filtreleme.
- Dosya silme.
- Zorunlu kanıt kontrolü.
- Dosya bütünlüğü.
- Dosya işlem geçmişi.
- Organizasyon izolasyonu.
- Görev bazlı yetkilendirme.
- Backend API entegrasyonu.
- Bakım ve arıza ekranlarıyla entegrasyon.
- Kaydet ve Göreve Dön işlemi.
- Önceki form bilgilerinin korunması.
- Gerçek kayıt özetleri.

Eksik olan işlemleri geliştir.

V6 migration henüz oluşturulmadıysa oluştur. Mevcut migration sıralamasını doğrula.

Migration zaten uygulanmışsa yeniden oluşturma veya önceki migration dosyasını değiştirme.

Backend ve Flutter testlerini çalıştır.

PDD-013 tamamlanmadan PDD-014 kodlamasına geçme.

## 8. İkinci geliştirme aşaması: PDD-014

PDD-013 geliştirmesi ve otomatik doğrulamaları tamamlandıktan sonra Kullanılan Malzemeler ve Parça Yönetimi modülüne geç.

Arşivlenen `014-material-and-part-management.md` dosyasındaki bütün gereksinimleri eksiksiz esas al.

Öncelikle mevcut veri modelini incele ve PDD-014'ün geliştirme öncesi karar değerlendirmesini tamamla.

Aşağıdaki genel teknik kararları onaylıyorum:

- Organizasyona bağlı yerel malzeme kataloğu kullanılabilir.
- Mevcut `kullanilan_malzemeler` tablosu korunmalıdır.
- Gerektiğinde ilişkisel veri bütünlüğünü sağlayan yeni tablolar oluşturulabilir.
- Malzeme kullanımı ve parça değişimi kayıtları transaction bütünlüğüyle ilişkilendirilmelidir.
- Parça değişiminde kullanılan malzeme iki kez sayılmamalıdır.
- Farklı ölçü birimleri ayrı hesaplanmalıdır.
- Miktar hesaplamalarında uygun kesin ondalık veri türü kullanılmalıdır.
- Farklı kullanım amaçlarına ait kayıtlar otomatik birleştirilmemelidir.
- Aynı isteğin ağ hatası nedeniyle tekrarlanması çift kayıt oluşturmamalıdır.
- Malzeme ve parça kayıtlarında işlem geçmişi korunmalıdır.
- Fotoğraf ilişkilendirmesinde PDD-013 altyapısı kullanılmalıdır.
- Ek malzeme ihtiyacı gerçekleşmiş malzeme kullanımından ayrı saklanmalıdır.
- Gerçek stok bilgisi yoksa sahte stok miktarı gösterilmemelidir.
- Malzeme kullanımı otomatik stok hareketi oluşturmamalıdır.
- Mevcut görev ve rol yetkileri genişletilmemelidir.

Kesin seri numarası benzersizlik kuralları, miktar hassasiyeti ve üst sınırları, nihai tablo ilişkileri, kayıtların kaydedilme davranışı ve görev tamamlanma koşullarına etkileri henüz açıkça onaylanmamışsa bunları ayrı teknik karar raporunda sun.

Önceden onaylanmış kararlar için tekrar onay isteme.

Ancak yeni yetki, veri kaybı, güvenlik kuralı değişikliği veya onaylanmamış iş kuralı gerektiren işlemleri kendiliğinden uygulama.

PDD-014 için gerekli karar onayı alındıktan sonra geliştirmeyi tamamla.

## 9. PDD-014 tamamlanma kapsamı

Aşağıdaki işlevlerin eksiksiz geliştirildiğini doğrula:

- Malzeme kataloğu.
- Malzeme seçimi.
- Malzeme ekleme, düzenleme ve silme.
- Miktar ve ölçü birimi doğrulamaları.
- Malzeme kullanım durumu.
- Parça değişimi.
- Eski ve yeni parça bilgileri.
- Seri numarası takibi.
- Değişim nedeni.
- Eski parçanın işlem durumu.
- Parça fotoğrafları.
- Ek malzeme ihtiyacı.
- Arama ve filtreleme.
- İstatistik kartları.
- Kaydet ve Göreve Dön işlemi.
- Kaydedilmemiş değişiklik kontrolü.
- Bakım ve arıza ekranlarıyla entegrasyon.
- Backend API işlemleri.
- Veritabanı kalıcılığı.
- Organizasyon izolasyonu.
- Rol bazlı yetkilendirme.
- İşlem geçmişi.

PDD-014 promptunda bulunan diğer gereksinimler de geçerlidir. Bu liste önceki promptun yerine geçmez.

## 10. Önceki modüllerin korunması

Aşağıdaki çalışan modüllerin davranışlarını bozma:

- Giriş ve oturum yönetimi.
- Ana Sayfa.
- Görevlerim.
- Görev Detayı.
- Bakım İşlemi.
- Arıza ve Servis İşlemi.
- Şirket yöneticisinin kendisine atanmış arıza ve servis görevleri.
- Mevcut görev süreleri.
- Dinamik kontrol listeleri.
- Güvenlik değerlendirmeleri.
- Taslak kayıt işlemleri.
- Alt navigasyon.

Fotoğraf veya malzeme ekranından önceki ekrana dönüldüğünde form bilgileri ve işlem başlangıç zamanı korunmalıdır.

## 11. Test ve doğrulama

Her modül için ayrı ayrı:

- Backend unit testleri.
- Backend integration testleri.
- Flutter unit testleri.
- Flutter widget testleri.
- Yetkilendirme testleri.
- Organizasyon izolasyonu testleri.
- Veritabanı bütünlüğü testleri.
- Hata senaryoları.
- Regresyon testleri.

çalıştır.

`flutter analyze` çalıştır.

Maven doğrulama işlemlerini gerçekleştir.

Mevcut testleri silme veya doğrulamalarını zayıflatma.

Test edilmeyen özellikleri başarılı olarak raporlama.

## 12. Yerel manuel test verileri

Her iki modül için kullanıcı tarafından manuel doğrulama yapılabilecek yerel test görevleri oluştur veya mevcut uygun görevleri kullan.

Gerekirse:

- `PDD-013-TEST`
- `PDD-014-TEST`

tanımlayıcılarını kullan.

Test verileri tekrar çalıştırıldığında çoğalmamalıdır.

Üretim ortamına otomatik yüklenmemelidir.

Önceki test görevlerini silme.

## 13. PDD dokümantasyonu

PDD-013 ve PDD-014 için kendi orijinal promptlarında belirtilen modül belgelerini eksiksiz hazırla.

Ayrıca aşağıdaki genel belgeleri güncelle:

- README.
- Prompt indeksi.
- ERD.
- Veri sözlüğü.
- Migration belgeleri.
- API sözleşmeleri.
- Navigasyon mimarisi.
- Gereksinim izlenebilirlik matrisi.
- Test sonuçları.
- Teknik karar belgeleri.

Gereksinimlerin hangi ekran, backend bileşeni, veritabanı tablosu ve test senaryosuyla karşılandığını göster.

## 14. Kesin çalışma sınırları

- CRM projesine müdahale etme.
- CRM veritabanına bağlanma.
- CRM entegrasyonunu gerçekleştirme.
- Android emülatörünü otomatik başlatma.
- Emülatörde otomatik giriş veya dokunma işlemi gerçekleştirme.
- Klavye ve fare otomasyonu kullanma.
- Selenium veya Appium cihaz testi çalıştırma.
- Git commit veya push yapma.
- Önceki migration dosyalarını değiştirme.
- Veritabanını sıfırlama.
- Kullanıcının mevcut süreçlerini kapatma.
- Gizli bilgileri kaynak koda veya belgelere ekleme.

Testler için başlattığın geçici süreçleri işlem sonunda kapat.

8082 portunun başlangıç ve bitiş durumunu raporla.

## 15. Sonuç raporu

Her modül için aşağıdaki bilgileri ayrı ayrı raporla:

1. Başlangıçta tespit edilen eksiklikler.
2. Tamamlanan geliştirmeler.
3. Oluşturulan ve güncellenen dosyalar.
4. Backend API endpointleri.
5. Veritabanı değişiklikleri.
6. Flyway migration sonuçları.
7. İş kuralları.
8. Güvenlik kontrolleri.
9. Yetkilendirme.
10. Backend test sonuçları.
11. Flutter test sonuçları.
12. Flutter analyze sonucu.
13. Regresyon testleri.
14. PDD arşivleme ve SHA-256 doğrulaması.
15. Gereksinim izlenebilirliği.
16. Yerel test görevleri.
17. Manuel kabul adımları.
18. Kalan eksiklikler.
19. Süreç ve port kontrolü.
20. Modülün gerçek tamamlanma durumu.

Yalnızca analiz ve prompt arşivleme yaparak çalışmayı sonlandırma.

Önceden onaylanan geliştirmeleri gerçekten gerçekleştir.

Onay bekleyen yeni kararlar varsa bunları açıkça belirt.

İki modül tamamlanmadan başka bir kullanıcı arayüzünün geliştirilmesine geçme.

Cihaz üzerindeki son manuel kabul kullanıcı tarafından gerçekleştirilecektir.