# PDD-013 – Fotoğraf ve Belge Yönetimi Modülünün Geliştirilmesi

## 1. Proje bağlamı

ELEVORA Mobile projesinin yedinci ana ekranı olan Fotoğraf ve Belge Yönetimi modülünü geliştir.

Proje dizini:

`C:\Mobil\ELEVORA Mobile`

Mevcut teknoloji altyapısı:

- Frontend: Flutter ve Dart
- Backend: Spring Boot ve Java 17
- Veritabanı: PostgreSQL
- Migration yönetimi: Flyway
- Kimlik doğrulama: JWT
- Backend portu: 8082
- Hedef mobil platform: Android
- Geliştirme yaklaşımı: Prompt Driven Development (PDD)

Mevcut katmanlı mimariyi, dosya organizasyonunu, isimlendirme standartlarını ve kodlama yaklaşımını koru.

Bu modül hem Bakım İşlemi hem de Arıza ve Servis İşlemi ekranlarında ortak olarak kullanılacaktır.

ELEVORA CRM web uygulamasıyla entegrasyon gerçekleştirme. Mobil uygulama bağımsız çalışmaya devam etmelidir.

## 2. PDD prompt arşivleme zorunluluğu

Kod geliştirmeye başlamadan önce bu promptun tamamını hiçbir değişiklik yapmadan aşağıdaki dosyaya kaydet:

`prompts/Modules/Documents/013-photo-and-document-management.md`

- Promptun hiçbir bölümünü özetleme.
- Cümleleri değiştirme.
- Gereksinimleri çıkarma.
- Prompt indeksine PDD-013 kaydını ekle.
- Arşivlenen içeriğin kaynak promptla eşleşmesini doğrula.
- Mümkünse SHA-256 doğrulaması gerçekleştir.
- Önceki PDD promptlarını değiştirme.

Stitch tasarım promptları ve görselleri proje sahibi tarafından daha sonra topluca dokümantasyona dahil edilecektir.

Bu aşamada verilen Stitch görselini uygulama tasarım referansı olarak kullan. Stitch promptunu tahmin ederek yeniden oluşturma.

Sonradan alınacak iş kuralı kararlarını PDD-013-A, revizyonları PDD-013-R01 gibi ayrı belgelerde sakla.

## 3. Geliştirme öncesi mevcut sistemi inceleme

Kod yazmadan önce aşağıdaki yapıları incele:

- PDD-001 mimari dokümanları.
- PDD-002 gereksinim dokümanları.
- PDD-003 veritabanı tasarımı.
- PDD-004 veritabanı uygulaması.
- PDD-005 ve sonraki kimlik doğrulama geliştirmeleri.
- PDD-010 Görev Detayı.
- PDD-011 Bakım İşlemi.
- PDD-012 Arıza ve Servis İşlemi.
- PDD-012-A ve PDD-012-B kararları.
- Mevcut Flyway migration dosyaları.
- Görev yetkilendirme mekanizmaları.
- Mevcut fotoğraf ve dosya veri modelleri.
- `saha_fotograflari` tablosu.
- Kontrol listesi cevapları ve uygunsuzluk kayıtları.
- Bakım ve arıza ekranlarındaki mevcut fotoğraf özetleri.
- Flutter API istemcisi ve token yenileme mekanizması.
- Ortak tema ve navigasyon bileşenleri.

Mevcut işlevleri yeniden oluşturma veya gereksiz yere değiştirme.

Veritabanı, dosya saklama, güvenlik veya yetkilendirme konusunda önemli bir karar belirsizse kodlamadan önce seçenekleri ve önerini raporla, proje sahibinin onayını bekle.

## 4. Modülün amacı

Saha personelinin gerçekleştirdiği bakım, arıza müdahalesi ve servis işlemlerine ilişkin fotoğraf ve teknik belgeleri kayıt altına almasını sağla.

Modül aşağıdaki işlemleri desteklemelidir:

- Kamera ile fotoğraf çekme.
- Galeriden fotoğraf seçme.
- Birden fazla fotoğraf seçme.
- Teknik belge yükleme.
- Fotoğraf ve belgeleri kategorilere ayırma.
- Açıklama ekleme.
- Dosyaları görüntüleme.
- Dosya bilgilerini düzenleme.
- Dosyaları silme.
- Dosya yükleme durumlarını takip etme.
- Başarısız yüklemeleri yeniden deneme.
- İlgili görev işlem ekranına geri dönme.

Bu ekran genel amaçlı dosya yöneticisi veya şirket belge arşivi değildir.

Bütün kayıtlar ilgili görevle ilişkilendirilmelidir.

## 5. Ortak ekran mimarisi

Bakım, arıza ve servis görevleri için ayrı fotoğraf yönetimi ekranları oluşturma.

Görev türüne göre dinamik çalışan tek bir ortak ekran geliştir.

Ekran en az aşağıdaki bağlam bilgilerini kullanmalıdır:

- Görev kimliği.
- Görev türü.
- Görev numarası.
- Kullanıcının geldiği işlem ekranı.
- Kullanıcının görev üzerindeki yetkileri.
- Varsa ilişkili kontrol maddesi veya uygunsuzluk kaydı.

Organizasyon ve kullanıcı kimlikleri güvenilir oturum bağlamından backend tarafından belirlenmelidir.

Frontend tarafından gönderilen organizasyon veya kullanıcı kimliğine güvenme.

## 6. Stitch tasarımının uygulanması

Proje sahibinin verdiği Stitch görselini temel görsel referans olarak kullan.

Mevcut uygulamanın kurumsal kimliğini koru.

Renk paleti:

- Ana kurumsal renk: `#102D4F`
- İkincil kurumsal renk: `#008F91`
- Ana arka plan: `#F5F7FA`
- Kart arka planı: `#FFFFFF`
- Ana metin: `#102D4F`
- İkincil metin: `#64748B`
- Kenarlık: `#E2E8F0`
- Başarı: `#16A34A`
- Uyarı: `#D97706`
- Hata: `#DC2626`
- Bilgilendirme: `#2563EB`

Mevcut tema içerisinde tanımlı renkleri ve ortak bileşenleri kullan.

Yeni bir kurumsal tema oluşturma.

Stitch tasarımını piksel düzeyinde kopyalamak zorunda değilsin. Mevcut uygulamanın bileşenleri, gerçek veri yapısı ve mobil kullanılabilirlik doğrultusunda gerekli uyarlamaları yap.

Yapılan önemli tasarım uyarlamalarını modül dokümantasyonunda açıkla.

Bütün kullanıcı arayüzü metinleri Türkçe olmalıdır.

## 7. Ekranın genel yerleşimi

Ekranda sırasıyla aşağıdaki bölümler bulunmalıdır:

1. Sabit üst uygulama çubuğu.
2. İlgili görev özet kartı.
3. Fotoğraf ve belge istatistikleri.
4. Hızlı dosya ekleme alanı.
5. Dosya türü sekmeleri.
6. Arama ve filtreleme alanı.
7. Fotoğraf galerisi.
8. Belge listesi.
9. Dosya yükleme durumları.
10. Veri gizliliği bilgilendirme kartı.
11. Sabit Kaydet ve Göreve Dön işlem alanı.
12. Mevcut beş sekmeli alt navigasyon.

Ana içerik dikey olarak kaydırılabilmelidir.

390 × 844 mantıksal piksel tasarım referansı kullanılabilir ancak ekran boyutlarını sabit kodlama.

Küçük Android ekranlarında taşma oluşmamalıdır.

## 8. Üst uygulama çubuğu

Başlık:

**Fotoğraf ve Belgeler**

Sol tarafta geri dönüş oku, sağ tarafta mevcut tasarım diline uygun bildirim ikonu bulunmalıdır.

Geri dönüş işlemi kullanıcıyı geldiği işlem ekranına yönlendirmelidir.

Bildirim ikonu mevcut bildirim davranışını korumalıdır. Henüz geliştirilmemiş bildirim özellikleri için sahte veri veya çalışmayan yeni bir bildirim mekanizması oluşturma.

Üst uygulama çubuğu kaydırma sırasında sabit kalmalıdır.

## 9. Görev özet kartı

İlgili göreve ait gerçek bilgiler gösterilmelidir:

- Görev türü.
- Görev numarası.
- Müşteri.
- Bina veya konum.
- Asansör.
- Atanmış personel.
- Görev durumu.

Kartın altında şu açıklama yer almalıdır:

“Eklenen fotoğraf ve belgeler bu görevle ilişkilendirilecektir.”

Mevcut veri modelinde müşteri veya asansör adı bulunmuyorsa sahte isim üretme.

Mevcut görev ekranlarının gerçek veri gösterim yaklaşımını kullan ve sınırlılıkları raporla.

Stitch görselindeki Akasya Konutları, Ahmet Yılmaz ve örnek görev numaralarını üretim ekranına sabit olarak ekleme.

## 10. İstatistik kartları

Yan yana üç kompakt istatistik kartı oluştur:

- Fotoğraf.
- Belge.
- Toplam Dosya.

Sayılar gerçek görev dosyalarından hesaplanmalıdır.

Başarılı kayıt ve silme işlemlerinden sonra dinamik olarak güncellenmelidir.

Henüz sunucu tarafından kabul edilmemiş dosyaları kaydedilmiş dosya sayısına dahil etme.

Bekleyen dosyaları ayrı yükleme durumu üzerinden göster.

## 11. Hızlı dosya ekleme alanı

“Yeni Dosya Ekle” başlığı altında üç işlem kartı oluştur.

### Fotoğraf Çek

- Kamera ikonu.
- Fotoğraf Çek başlığı.
- Kamerayı aç açıklaması.
- Gerçek cihaz kamera işlemi.

### Galeriden Seç

- Galeri ikonu.
- Galeriden Seç başlığı.
- Fotoğraf ekle açıklaması.
- Çoklu fotoğraf seçimi desteği.

### Belge Ekle

- Dosya ikonu.
- Belge Ekle başlığı.
- PDF ve dosya açıklaması.
- İşletim sisteminin dosya seçicisi.

Mevcut Flutter sürümüyle uyumlu paketleri incele.

Gerekirse `image_picker` ve `file_picker` gibi uygun paketleri kullan.

Paket sürümlerini doğrulamadan rastgele bağımlılık ekleme.

Kullanılan paketlerin gerekçesini dokümante et.

## 12. Kamera ve cihaz izinleri

Android kamera ve fotoğraf seçme davranışlarını destekle.

İzin reddedildiğinde kullanıcıya anlaşılır Türkçe açıklama göster.

Kamera izni gerektiğinde:

Başlık: Kamera Erişimi

Açıklama: Göreve ait fotoğrafları çekebilmek için kamera erişimine izin vermeniz gerekmektedir.

İşlemler:

- Vazgeç.
- İzin Ver.

Kalıcı izin reddinde, platformun desteklediği şekilde Ayarlara Git seçeneği sun.

Android sistem fotoğraf seçicisini ve kapsamı sınırlı dosya erişimini tercih et.

Gereksiz geniş depolama izinleri isteme.

Konum, mikrofon veya rehber izni isteme.

Kullanıcı seçim işlemini iptal ederse hata mesajı gösterme ve boş kayıt oluşturma.

Android üzerinde seçim sırasında uygulama sürecinin işletim sistemi tarafından sonlandırılması gibi durumları kullanılan paketin desteklediği kurtarma mekanizmaları kapsamında değerlendir.

iOS için bu aşamada ayrı derleme veya cihaz testi gerçekleştirme.

## 13. Dosya türü sekmeleri

Aşağıdaki ekran içi sekmeleri oluştur:

- Tümü.
- Fotoğraflar.
- Belgeler.

Her sekmede ilgili dosya sayısını göster.

Aktif sekmeye göre görüntülenen kayıtları filtrele.

Varsayılan sekme Tümü olmalıdır.

Bu sekmeleri ana navigasyonla karıştırma.

## 14. Arama, filtreleme ve sıralama

Arama alanı yer tutucusu:

“Dosya veya açıklama ara...”

Arama aşağıdaki alanlarda çalışmalıdır:

- Dosya adı.
- Açıklama.

Filtre seçenekleri:

- Dosya kategorisi.
- Dosya türü.
- Eklenme tarihi.
- Yükleme durumu.

Sıralama seçenekleri:

- En yeni eklenenler.
- En eski eklenenler.
- Dosya adına göre.

Varsayılan sıralama en yeni eklenenler olmalıdır.

Filtreleme seçeneklerini BottomSheet içerisinde göster.

Arama, sekme ve filtreler birlikte çalışabilmelidir.

Filtreleri temizleme işlemi bulunmalıdır.

Arama sonucunda kayıt yoksa:

“Aramanıza uygun dosya bulunamadı.”

mesajını göster.

## 15. Fotoğraf kategorileri

Görev türüne göre kategori seçeneklerini dinamik olarak belirle.

### Bakım görevleri

- Bakım Öncesi.
- Bakım Sırasında.
- Bakım Sonrası.
- Uygunsuzluk.
- Genel Durum.
- Diğer.

### Arıza ve servis görevleri

- Müdahale Öncesi.
- Arıza Tespiti.
- Müdahale Sırasında.
- Parça Değişimi.
- Müdahale Sonrası.
- Genel Durum.
- Diğer.

Mevcut veritabanı kategori değerlerini incele.

Kategori değerlerini backend ve frontend arasında tutarlı hâle getir.

Türkçe kullanıcı arayüzü etiketleri ile kalıcı teknik değerleri birbirinden ayır.

Backend, görev türüyle uyumsuz kategorileri reddetmelidir.

Mevcut kategori verilerini bozma veya sessizce farklı kategorilere dönüştürme.

## 16. Fotoğraf galerisi

“Görev Fotoğrafları” başlığı altında iki sütunlu fotoğraf galerisi oluştur.

Her kartta aşağıdaki bilgiler bulunmalıdır:

- Gerçek fotoğraf ön izlemesi.
- Kategori etiketi.
- Kısa açıklama veya dosya adı.
- Eklenme tarihi veya saati.
- Yükleme durumu.
- Üç noktalı işlem menüsü.

Görsel yüklenirken uygun yükleniyor bileşeni göster.

Görsel alınamadığında tekrar deneme seçeneği veya hata durumu göster.

Başka bir fotoğrafı yanlışlıkla ilgili kaydın ön izlemesi olarak gösterme.

Uzun dosya adları taşma oluşturmamalıdır.

Fotoğraf kartına dokunulduğunda tam ekran ön izleme açılmalıdır.

## 17. Yeni fotoğraf ekleme kartı

Fotoğraf galerisinin son hücresinde kesikli kenarlıklı bir ekleme kartı oluştur.

İçeriği:

- Kamera ve artı ikonu.
- Fotoğraf Ekle.
- Yeni görsel ekleyin.

Dokunulduğunda kamera veya galeri seçeneklerini göster.

Görev düzenlemeye kapalıysa bu kart üzerinden dosya eklenememelidir.

## 18. Fotoğraf bilgileri

Yeni fotoğraf seçildiğinde veya mevcut fotoğraf düzenlendiğinde BottomSheet aç.

Başlık:

“Fotoğraf Bilgileri”

Alanlar:

- Fotoğraf ön izlemesi.
- Kategori.
- Açıklama.
- İsteğe bağlı ilişkili kontrol maddesi veya uygunsuzluk kaydı.
- Dosya adı.
- Dosya boyutu.

Kategori seçimi zorunludur.

Açıklama çok satırlı metin alanı olmalıdır.

Açıklama yer tutucusu:

“Fotoğrafın neyi gösterdiğini açıklayınız...”

Dosya adı ve boyutu gerçek seçilen dosyadan alınmalıdır.

Kontrol maddesi ilişkisi isteğe bağlıdır.

Kullanıcı belirli bir kontrol maddesinden gelmişse mevcut geçerli ilişki otomatik seçilebilir.

Backend ilişkili kontrol maddesinin aynı göreve ait olduğunu doğrulamalıdır.

Birden fazla fotoğraf seçildiğinde her fotoğrafın bilgileri bağımsız olarak düzenlenebilmelidir.

Kullanıcı bilgileri onaylamadan otomatik olarak dosya yükleme.

Butonlar:

- Vazgeç.
- Fotoğrafı Kaydet.

## 19. Fotoğraf işlem menüsü

Aşağıdaki işlemleri destekle:

- Fotoğrafı Görüntüle.
- Bilgileri Düzenle.
- Kategoriyi Değiştir.
- Fotoğrafı Sil.

Bilgileri düzenleme ve kategori değiştirme işlemlerinde mevcut dosya içeriğini yeniden yüklemek zorunlu olmamalıdır.

Yetkisiz veya düzenlemeye kapalı işlemler kullanıcıya sunulmamalıdır.

Backend yetkilendirmesi ayrıca uygulanmalıdır.

## 20. Tam ekran fotoğraf ön izlemesi

Fotoğraf ön izlemesinde:

- Büyük görsel.
- Kapatma veya geri dönüş.
- Kategori.
- Açıklama.
- Eklenme tarihi ve saati.
- Yakınlaştırma.
- Aynı görevin fotoğrafları arasında sağa ve sola geçiş.

bulunmalıdır.

Flutter `InteractiveViewer` ve `PageView` gibi uygun bileşenleri değerlendir.

Ön izleme yalnızca kullanıcının erişim yetkisi bulunan görev dosyalarını içermelidir.

Yetki gerektiren dosya isteklerinde mevcut JWT altyapısını kullan.

Herkese açık dosya URL'leri oluşturma.

## 21. Belge listesi

“Görev Belgeleri” başlığı altında dikey belge kartları oluştur.

Her kartta:

- Dosya türü ikonu.
- Dosya adı.
- Belge kategorisi.
- Dosya boyutu.
- Eklenme tarihi veya saati.
- Yükleme durumu.
- Üç noktalı işlem menüsü.

bulunmalıdır.

PDF belgeleri için uygun PDF ikonu kullan.

Uzun dosya adlarını mobil ekran genişliğine uygun göster.

Belgeye dokunulduğunda yetkili bir ön izleme veya uygun cihaz görüntüleyicisi açılmalıdır.

Belge içeriği güvenli şekilde alınmalıdır.

Dosyayı herkese açık bir dizine kaydetme veya başka uygulamalara otomatik olarak gönderme.

## 22. Belge kategorileri

Aşağıdaki kategorileri destekle:

- Teknik Doküman.
- Ölçüm ve Test Belgesi.
- Servis Formu.
- Bakım Belgesi.
- Parça Belgesi.
- Diğer.

Belge kategorisi zorunlu olmalıdır.

Belge açıklaması isteğe bağlı olmalıdır.

Belge bilgilerini düzenleme ve silme işlemleri desteklenmelidir.

Belge listesi altında “Yeni Belge Ekle” butonu bulunmalıdır.

## 23. Dosya türü ve boyut sınırları

Başlangıç için aşağıdaki dosya türlerini öner:

- JPEG.
- JPG.
- PNG.
- PDF.

Başlangıç dosya boyutu sınırı olarak dosya başına 10 MB öner.

Bu değerler Stitch belgesinde örnek olarak verilmiştir ve kesinleşmiş sistem iş kuralları değildir.

Kodlamadan önce mevcut proje ayarlarını ve veritabanı sınırlamalarını incele.

Dosya boyutu, desteklenen türler, görev başına toplam dosya sınırı ve depolama politikası için proje sahibine uygulanabilir bir öneri sun.

Onaylanan sınırları merkezi backend yapılandırmasından yönet.

Frontend doğrulaması backend doğrulamasının yerine geçmemelidir.

Dosya uzantısına tek başına güvenme.

MIME türünü, dosya imzasını ve desteklenen içerik yapısını backend üzerinde doğrula.

Boş, okunamayan, desteklenmeyen veya izin verilen boyutu aşan dosyaları reddet.

## 24. Dosya saklama mimarisi

Mevcut `saha_fotograflari` tablosunu ve ilişkilerini incele.

Fotoğraf ve belgelerin fiziksel içeriklerinin nerede saklanacağını belirlemek için mevcut mimariyi değerlendir.

Önerilen yaklaşım:

- Dosya metaverilerini PostgreSQL üzerinde saklamak.
- Dosya içeriklerini backend tarafından yönetilen özel bir depolama alanında saklamak.
- Dosya erişimini yetkili backend endpointleri üzerinden sağlamak.
- Depolama erişimini servis arayüzü arkasında soyutlamak.
- İleride uzaktan erişilebilir kalıcı depolamaya geçişi kolaylaştırmak.

Bu yaklaşımı kesin karar olarak kabul etmeden önce mevcut altyapıyla uyumluluğunu incele ve proje sahibinin onayına sun.

Dosya içeriklerini Git deposuna dahil etme.

Geçici veya kalıcı kullanıcı dosyalarını kaynak kod klasöründe tutma.

Dosya yolu oluştururken kullanıcı tarafından gönderilen dosya adını fiziksel depolama anahtarı olarak kullanma.

Tahmin edilemeyen sunucu üretimli dosya kimlikleri kullan.

Path traversal, dosya adı çakışması ve yetkisiz dosya erişimine karşı koruma sağla.

Depolama hatalarında sahte başarılı kayıt oluşturma.

Dosya içeriği ve veritabanı metaverisi arasındaki tutarlılığı sağlayacak hata telafi mekanizmasını tasarla.

## 25. Veritabanı tasarımı ve migration

Mevcut Flyway V1–V5 migration dosyalarını incele.

Uygulanmış migration dosyalarını değiştirme.

Öncelikle `saha_fotograflari` tablosunun gereksinimleri ne ölçüde karşıladığını belirle.

Belge kayıtları için ayrı bir tablo veya ortak dosya veri modeli gerekip gerekmediğini analiz et.

Mevcut fotoğraf kayıtlarını gereksiz yere yeni bir tabloya kopyalama.

Veritabanı modelinde en az aşağıdaki bilgilerin karşılanmasını değerlendir:

- Dosya kimliği.
- Organizasyon ilişkisi.
- Görev ilişkisi.
- Dosyayı ekleyen kullanıcı.
- Dosya türü.
- Orijinal dosya adı.
- Sunucu depolama anahtarı.
- MIME türü.
- Dosya boyutu.
- Kategori.
- Açıklama.
- İsteğe bağlı kontrol maddesi veya uygunsuzluk ilişkisi.
- Oluşturulma zamanı.
- Güncellenme zamanı.
- Silme veya kayıt yaşam döngüsü bilgisi.
- Gerekliyse dosya bütünlük özeti.

Mevcut modelde karşılığı bulunan alanları yeniden oluşturma.

Yeni tablo, kolon veya önemli veri modeli değişikliği gerekiyorsa gerekçesini raporla.

Gerekli kararlar onaylandıktan sonra sıradaki uygun Flyway migration dosyasını oluştur. Mevcut son sürüm V5 ise V6 kullan.

Migration önce izole PostgreSQL ortamında doğrulanmalıdır.

Mevcut bakım, arıza ve servis verileri korunmalıdır.

ERD, veri sözlüğü ve migration belgelerini güncelle.

## 26. Backend API tasarımı

Mevcut API isimlendirme standartlarını koru.

Aşağıdaki endpoint yapısını öneri olarak değerlendir:

- `GET /api/tasks/{taskId}/attachments`
- `POST /api/tasks/{taskId}/attachments`
- `GET /api/tasks/{taskId}/attachments/{attachmentId}`
- `GET /api/tasks/{taskId}/attachments/{attachmentId}/content`
- `PATCH /api/tasks/{taskId}/attachments/{attachmentId}`
- `DELETE /api/tasks/{taskId}/attachments/{attachmentId}`

Gerekirse mevcut proje standartlarına göre isimleri uyarlayabilirsin.

Nihai endpoint sözleşmesini dokümante et.

Dosya yükleme işlemlerinde uygun multipart/form-data yaklaşımını kullan.

Metaveri güncelleme işlemlerini dosya içeriği yüklemesinden ayır.

Listeleme yanıtlarında dosyanın tamamını Base64 olarak gönderme.

Görsel ön izleme ve belge içeriği için kontrollü içerik erişimi sağla.

Hata yanıtları mevcut backend hata formatına uygun olmalıdır.

Uygun HTTP durum kodlarını kullan.

Dosya yükleme ve içerik indirme işlemlerinde mevcut JWT kimlik doğrulama ve token yenileme altyapısıyla uyum sağla.

## 27. Backend yetkilendirme

Her dosya işlemi için backend üzerinde aşağıdaki kontrolleri gerçekleştir:

- Kullanıcı kimliği doğrulanmış mı?
- Kullanıcı hesabı aktif mi?
- Görev kullanıcının organizasyonuna ait mi?
- Kullanıcının ilgili görev üzerinde işlem yetkisi var mı?
- Dosya belirtilen göreve ait mi?
- Görev düzenlemeye açık mı?
- İlişkili kontrol maddesi aynı göreve ait mi?
- Dosya işlemi mevcut görev durumuyla uyumlu mu?

FIELD_PERSONNEL rolü yalnızca mevcut yetkileri kapsamındaki görev dosyalarını yönetebilmelidir.

PDD-012-B kapsamında COMPANY_ADMIN rolüne kendi organizasyonunda kendisine atanmış arıza ve servis görevlerinde saha işlemi yetkisi verilmiştir.

Fotoğraf ve belge modülü bu onaylanmış yetki kapsamıyla uyumlu olmalıdır.

PDD-011 Bakım İşlemi modülünde yönetici saha işlemi yetkisi henüz tanımlanmamıştır.

Bu modül üzerinden yöneticinin bakım yetkisini dolaylı olarak genişletme.

Bakım ve arıza yetkilendirmesi arasındaki mevcut farkı koru ve raporla.

Başka teknisyenlerin görev dosyalarını yönetme veya şirket genelindeki dosyaları listeleme yetkisi ekleme.

Mevcut yönetici görüntüleme yetkilerini izinsiz değiştirme.

Frontend üzerindeki buton gizleme işlemleri güvenlik kontrolü olarak yeterli kabul edilmemelidir.

## 28. Görev durumuna bağlı düzenleme

Dosya ekleme, düzenleme ve silme işlemlerinde mevcut görev düzenlenebilirlik kurallarını kullan.

Yönetici onayına gönderilmiş, tamamlanmış, kapatılmış veya iptal edilmiş görevlerde mevcut iş kurallarına aykırı değişiklik yapılmasına izin verme.

Görev durumu yükleme sırasında değişirse backend son kayıt anında yetkiyi yeniden doğrulamalıdır.

Mevcut revizyon iş akışları varsa bunlarla uyumlu davran.

Yeni görev durumları oluşturma.

## 29. Dosya yükleme durumları

Aşağıdaki durumları kullanıcıya açık şekilde göster:

- Kaydedildi.
- Yükleniyor.
- Yükleme Bekliyor.
- Yükleme Başarısız.

Yükleniyor durumunda gerçek aktarım ilerlemesini göstermek mümkünse yüzdelik değer ve ilerleme çubuğu kullan.

Sahte veya rastgele ilerleme yüzdesi üretme.

Kaydedildi durumunu yalnızca backend başarılı ve kalıcı kayıt sonucunu doğruladığında göster.

Cihazda geçici olarak bulunan dosyayı sunucuya kaydedilmiş gibi gösterme.

Başarısız yüklemelerde Tekrar Dene işlemi sun.

Aynı yükleme isteğinin ağ kesintisi nedeniyle yeniden gönderilmesi halinde mükerrer kayıt oluşmasını engelleyecek yaklaşımı değerlendir.

Bu aşamada tam çevrimdışı senkronizasyon altyapısı geliştirme.

Yükleme bekliyor durumu mevcut oturum içindeki bekleyen dosyaları ifade edebilir. Kalıcı çevrimdışı kuyruk desteği yoksa bunu açıkça dokümante et.

## 30. Dosya silme

Silme öncesinde onay penceresi göster.

Başlık:

“Dosyayı Sil”

Açıklama:

“Bu dosyayı görev kayıtlarından kaldırmak istediğinizden emin misiniz?”

Butonlar:

- Vazgeç.
- Sil.

Silme işlemi kullanıcının cihaz galerisindeki orijinal fotoğrafı silmemelidir.

Yalnızca görevle ilişkilendirilmiş dosya kaydını ve onaylanan saklama politikası kapsamında ilgili sunucu içeriğini etkilemelidir.

Dosya bir kontrol maddesi veya uygunsuzluk kaydıyla ilişkiliyse kullanıcıya olası kanıt eksikliği hakkında uyarı göster.

Mevcut güvenlik veya rapor hazırlık kurallarını zayıflatma.

Zorunlu kanıtların silinmesine ilişkin kesin iş kuralı mevcut dokümanlarda belirlenmemişse proje sahibinden karar iste.

Silme politikası, kayıt geçmişi ve fiziksel dosyanın kaldırılması konusunda mevcut veri saklama yaklaşımını incele.

## 31. Kaydetme davranışı

Fotoğraf ve belge ekleme işlemlerinin kayıt yaşam döngüsünü açık ve tutarlı tasarla.

Önerilen yaklaşım:

- Kullanıcı dosyayı seçer.
- Dosya bilgilerini doldurur.
- Fotoğrafı Kaydet veya Belgeyi Kaydet işlemini onaylar.
- Dosya backend'e yüklenir.
- Backend doğrulaması ve kalıcı kayıt tamamlanır.
- Kayıt Kaydedildi durumuna geçer.

Mevcut kaydedilmiş dosyalarla henüz yüklenmemiş dosyaları birbirinden ayır.

“Kaydet ve Göreve Dön” işlemi sırasında bekleyen değişiklikler ve yüklemeler kontrol edilmelidir.

Başarısız yüklemeleri sessizce yok sayma.

Kaydetmeden Çık işlemi daha önce başarıyla kaydedilmiş dosyaları otomatik olarak silmemelidir.

Bu kayıt modelini geliştirme öncesinde proje sahibine sun ve onay al.

## 32. Bakım İşlemi entegrasyonu

PDD-011 Bakım İşlemi ekranındaki fotoğraf bölümünü incele.

Fotoğraf ve Belge Yönetimi ekranına gerçek navigasyon bağlantısı ekle.

Görev kimliğini doğru şekilde aktar.

Kullanıcı geri döndüğünde:

- Önceden girilmiş kontrol listesi cevapları.
- Bakım notları.
- Bulgular.
- Genel değerlendirme.
- Diğer form alanları.
- Mevcut işlem süresi.

korunmalıdır.

Dosya sayıları ve ilgili özetler gerçek backend kayıtlarından yenilenmelidir.

Fotoğraf yönetimine geçiş bakım formunun yeniden oluşturulmasına veya veri kaybına neden olmamalıdır.

## 33. Arıza ve Servis İşlemi entegrasyonu

PDD-012 Arıza ve Servis İşlemi ekranındaki fotoğraf bölümünü incele.

Ortak Fotoğraf ve Belge Yönetimi ekranına bağlantı ekle.

Arıza ve servis görevleri aynı ortak modülü kullanmalıdır.

Geri dönüşte:

- İlk inceleme.
- Teşhis.
- Müdahale bilgileri.
- Kontrol sonuçları.
- Güvenlik değerlendirmesi.
- Takip bilgileri.
- Mevcut işlem süresi.

korunmalıdır.

PDD-012-A kapsamında tanımlanan güvenlik kurallarını değiştirme.

PDD-012-B kapsamında onaylanan yönetici yetkilendirmesini koru.

Dosya eklenmesi görevin tamamlanmasına veya güvenli kullanım için otomatik olarak uygun kabul edilmesine neden olmamalıdır.

## 34. Sabit alt işlem alanı

Alt navigasyonun hemen üzerinde kayıt özeti göster.

Örnek:

“3 fotoğraf ve 1 belge kaydedildi.”

Bu sayılar gerçek kayıtlardan alınmalıdır.

Ana işlem butonu:

“Kaydet ve Göreve Dön”

Buton koyu lacivert arka planlı ve beyaz metinli olmalıdır.

Başarılı işlem sonrasında kullanıcı geldiği Bakım İşlemi veya Arıza ve Servis İşlemi ekranına dönmelidir.

Kayıt başarısızsa otomatik olarak geri dönme.

Bu buton:

- Görevi tamamlamamalı.
- Raporu onaylamamalı.
- Yöneticiye göndermemeli.
- İşlem süresini sıfırlamamalı.

## 35. Alt navigasyon

Mevcut beş sekmeli navigasyonu koru:

1. Ana Sayfa.
2. Görevler.
3. Takvim.
4. Müşteriler.
5. Ayarlar.

Fotoğraf ve Belge Yönetimi ekranında Görevler sekmesi aktif olmalıdır.

Yeni Fotoğraflar veya Belgeler ana navigasyon sekmesi oluşturma.

Mevcut ortak navigasyon bileşenini kullan.

Yöneticiye özel mevcut navigasyon yapısı bulunuyorsa onu izinsiz değiştirme.

## 36. Kaydedilmemiş değişiklikler

Kullanıcı bekleyen değişikliklerle ekrandan ayrılmak istediğinde uyarı göster.

Başlık:

“Kaydedilmemiş Dosyalar”

Açıklama:

“Eklediğiniz dosyalarda kaydedilmemiş değişiklikler bulunuyor. Ekrandan ayrılmadan önce değişikliklerinizi kaydetmek ister misiniz?”

İşlemler:

- İşleme Dön.
- Kaydet ve Çık.
- Kaydetmeden Çık.

Geri dönüş oku, Android sistem geri tuşu ve alt navigasyon geçişlerinde tutarlı davran.

Devam eden yüklemeler varsa kullanıcıyı bilgilendir.

Devam eden istekleri iptal etme veya tamamlanmasını bekleme davranışını güvenli şekilde yönet.

Başarıyla kaydedilmiş kayıtlarla bekleyen değişiklikleri birbirinden ayır.

## 37. Boş, yükleniyor ve hata durumları

Fotoğraf bulunmadığında:

“Henüz fotoğraf eklenmedi.”

“Göreve ait fotoğrafları kamera veya galeriden ekleyebilirsiniz.”

Belge bulunmadığında:

“Henüz belge eklenmedi.”

“Göreve ait teknik belgeleri buradan ekleyebilirsiniz.”

Aşağıdaki durumları ayrıca destekle:

- İlk veri yükleme.
- Backend bağlantı hatası.
- Yetki hatası.
- Görevin bulunamaması.
- Dosya ön izleme hatası.
- Kamera izninin reddedilmesi.
- Dosyanın okunamaması.
- Desteklenmeyen dosya türü.
- Dosya boyutu sınırının aşılması.
- Kategori seçilmemesi.
- Yükleme başarısızlığı.
- Silme başarısızlığı.
- Metaveri güncelleme başarısızlığı.

Kullanıcıya anlaşılır Türkçe mesajlar göster.

Backend stack trace, fiziksel dosya yolu veya hassas sistem bilgilerini kullanıcı arayüzüne yansıtma.

## 38. Veri gizliliği

Ekranın alt içerik bölümünde bilgilendirme kartı oluştur.

Başlık:

“Göreve Ait Dosyalar”

Açıklama:

“Eklediğiniz fotoğraf ve belgeler ilgili görev kaydıyla ilişkilendirilir ve yetkili kişiler tarafından görüntülenebilir.”

Ek açıklama:

“Yalnızca görevle ilgili görselleri ve belgeleri ekleyiniz. Gereksiz kişisel bilgileri içeren dosyaları yüklemeyiniz.”

Herkese açık dosya paylaşımı veya sosyal medya paylaşımı ekleme.

Dosya içeriğini, erişim tokenlarını veya kişisel bilgileri uygulama loglarına yazma.

Fotoğraflardaki EXIF ve konum metaverilerinin gizlilik ve teknik kanıt gereksinimleri açısından nasıl ele alınacağını incele.

Mevcut bir politika yoksa dosya bütünlüğünü etkileyen otomatik metaveri temizleme işlemlerini onaysız uygulama.

## 39. Flutter katmanlı mimari

Mevcut frontend katmanlarını koru.

Gerektiği ölçüde aşağıdaki sorumlulukları ayrı bileşenlerde yönet:

- Dosya modelleri.
- API servisleri.
- Repository.
- Durum yönetimi.
- Dosya seçme servisleri.
- Yükleme işlemleri.
- Fotoğraf kartı.
- Belge kartı.
- Kategori etiketi.
- Yükleme durum bileşeni.
- Fotoğraf ön izleme.
- Dosya bilgileri BottomSheet.
- Filtreleme BottomSheet.

Bütün iş mantığını tek bir ekran dosyasına yerleştirme.

Mevcut durum yönetimi teknolojisini koru.

Yeni bir state management kütüphanesine geçme.

Dosya seçicileri ve ağ işlemlerini otomatik testlerde taklit edilebilir servis arayüzleri üzerinden yönet.

## 40. Backend katmanlı mimari

Mevcut Spring Boot mimarisine uygun şekilde gerekli bileşenleri oluştur:

- Controller.
- Service.
- Service implementation.
- Repository.
- Entity.
- DTO.
- Mapper.
- Validation.
- Storage service.
- Exception handling.
- Security kontrolleri.

Dosya saklama, dosya metaverisi ve yetkilendirme sorumluluklarını birbirinden ayır.

Controller içerisinde doğrudan veritabanı veya dosya sistemi iş mantığı oluşturma.

Mevcut exception handling ve API hata sözleşmesini koru.

## 41. Backend test senaryoları

En az aşağıdaki davranışları otomatik testlerle doğrula:

1. Yetkili saha personeli kendi bakım görevine fotoğraf ekleyebilir.
2. Yetkili saha personeli kendi arıza görevine fotoğraf ekleyebilir.
3. Servis görevine belge eklenebilir.
4. Bir göreve birden fazla fotoğraf eklenebilir.
5. Görev dosyaları doğru listelenir.
6. Fotoğraf ve belge sayıları doğru hesaplanır.
7. Fotoğraf kategorisi güncellenebilir.
8. Dosya açıklaması güncellenebilir.
9. Yetkili dosya içeriği görüntülenebilir.
10. Yetkili dosya silinebilir.
11. Başka teknisyenin görevine dosya eklenemez.
12. Başka organizasyonun dosyaları listelenemez.
13. Başka organizasyonun dosya içeriği alınamaz.
14. Başka göreve ait dosya kimliği kullanılarak erişim sağlanamaz.
15. Başka organizasyonun dosyası düzenlenemez.
16. Başka organizasyonun dosyası silinemez.
17. Kimlik doğrulaması olmadan dosya işlemi yapılamaz.
18. Desteklenmeyen dosya türü reddedilir.
19. Yanlış MIME veya dosya imzası reddedilir.
20. Boyut sınırını aşan dosya reddedilir.
21. Boş dosya reddedilir.
22. Geçersiz kategori reddedilir.
23. Görev türüyle uyumsuz kategori reddedilir.
24. Başka göreve ait kontrol maddesi ilişkilendirilemez.
25. Düzenlemeye kapalı göreve dosya eklenemez.
26. Düzenlemeye kapalı görev dosyası değiştirilemez.
27. Düzenlemeye kapalı görev dosyası silinemez.
28. Zararlı dosya adı veya path traversal girişimi güvenli şekilde ele alınır.
29. Aynı isimli dosyalar birbirinin üzerine yazılmaz.
30. Depolama başarısızlığında başarılı kayıt oluşturulmaz.
31. Veritabanı kayıt hatasında sahipsiz dosya oluşumu güvenli şekilde ele alınır.
32. Yeniden gönderilen yükleme isteğinde mükerrer kayıt politikası uygulanır.
33. COMPANY_ADMIN kendisine atanmış arıza görevinde onaylanmış yetkileri kapsamında dosya yönetebilir.
34. COMPANY_ADMIN başka teknisyenin görev dosyalarını bu yetki üzerinden değiştiremez.
35. COMPANY_ADMIN bakım yetkisi izinsiz genişletilmez.
36. Mevcut bakım ve arıza güvenlik doğrulamaları korunur.
37. Görev durumu yükleme sırasında değiştiğinde yetkisiz kayıt engellenir.

Onaylanan dosya saklama ve silme politikalarına göre gerekli ek testleri oluştur.

Gerçekleştirilmeyen testleri başarılı olarak raporlama.

## 42. Flutter test senaryoları

En az aşağıdaki davranışları birim ve widget testleriyle doğrula:

1. Ekran gerçek görev bilgilerini gösterir.
2. Fotoğraf ve belge sayıları doğru gösterilir.
3. Tümü sekmesi çalışır.
4. Fotoğraflar sekmesi çalışır.
5. Belgeler sekmesi çalışır.
6. Dosya adıyla arama yapılabilir.
7. Açıklamayla arama yapılabilir.
8. Kategori filtresi çalışır.
9. Sıralama çalışır.
10. Filtreler temizlenebilir.
11. Boş fotoğraf durumu gösterilir.
12. Boş belge durumu gösterilir.
13. Arama sonucu boş durumu gösterilir.
14. Yükleniyor durumu gösterilir.
15. Backend hata durumu gösterilir.
16. Kamera seçimi iptal edildiğinde boş kayıt oluşmaz.
17. Galeriden çoklu seçim desteklenir.
18. Fotoğraf kategorisi zorunlu doğrulanır.
19. Dosya boyutu sınırı kontrol edilir.
20. Yükleme başarısızlığı gösterilir.
21. Tekrar Dene işlemi çalışır.
22. Başarılı kayıt sonrasında sayılar güncellenir.
23. Fotoğraf bilgileri düzenlenebilir.
24. Silme onayı gösterilir.
25. Silme iptalinde kayıt korunur.
26. Yetkisiz düzenleme işlemleri sunulmaz.
27. Bakım görevinde bakım kategorileri gösterilir.
28. Arıza görevinde arıza kategorileri gösterilir.
29. Kaydedilmemiş değişiklik uyarısı çalışır.
30. Başarısız kayıt sonrasında otomatik geri dönüş gerçekleşmez.
31. Bakım İşlemi ekranına doğru geri dönülür.
32. Arıza ve Servis İşlemi ekranına doğru geri dönülür.
33. Önceki işlem formunun durumu korunur.
34. İşlem süresi sıfırlanmaz.
35. Alt navigasyon korunur.
36. Küçük Android ekranında taşma oluşmaz.

Kamera, galeri ve dosya seçici işlemlerini otomatik testlerde uygun mock veya fake servislerle doğrula.

Mock testlerini gerçek cihaz kamera doğrulaması olarak raporlama.

## 43. Yerel test verileri

Manuel doğrulama için mevcut test organizasyonunu ve saha personeli hesabını kullan.

Mevcut PDD-011 ve PDD-012 test görevlerini koru.

Gerekirse aşağıdaki tanımlara sahip yeni yerel test görevleri oluştur:

- `PDD-013-MAINTENANCE-TEST`
- `PDD-013-FAULT-TEST`
- `PDD-013-SERVICE-TEST`

Mevcut görevlerin yeniden kullanılması daha uygunsa gereksiz yeni görev oluşturma.

Yerel örnek veri betiği tekrar çalıştırıldığında kayıtları çoğaltmamalıdır.

Örnek fotoğraf ve PDF dosyaları gerekiyorsa gerçek kişisel bilgi içermeyen sentetik test dosyaları kullan.

Stitch ekranındaki örnek fotoğrafları gerçek saha kanıtı olarak kaydetme.

Üretim ortamında otomatik test verisi oluşturma.

## 44. Regresyon testleri

Aşağıdaki mevcut modüllerin çalışmaya devam ettiğini doğrula:

- Giriş.
- Kimlik doğrulama.
- Token yenileme.
- Ana Sayfa.
- Görevlerim.
- Görev Detayı.
- Bakım İşlemi.
- Arıza ve Servis İşlemi.
- Mevcut yönetici yetkilendirmesi.
- Organizasyon izolasyonu.
- Güvenlik doğrulamaları.
- Ortak navigasyon.

Önceki testleri silme, devre dışı bırakma veya başarılı sonuç elde etmek için gevşetme.

Backend Maven test ve verify işlemlerini çalıştır.

Flutter test ve flutter analyze işlemlerini çalıştır.

## 45. Manuel kabul senaryoları

Proje sahibinin manuel olarak doğrulayabileceği adımları dokümante et.

Senaryolar:

1. Saha personeli hesabıyla giriş.
2. Aktif bakım görevini açma.
3. Fotoğraf ve Belgeler ekranına geçme.
4. Kameradan fotoğraf ekleme.
5. Galeriden birden fazla fotoğraf seçme.
6. Kategori ve açıklama belirleme.
7. PDF belge yükleme.
8. Fotoğraf ön izleme ve yakınlaştırma.
9. Dosya bilgilerini düzenleme.
10. Arama ve filtreleme.
11. Dosya silme.
12. Başarısız yüklemeyi tekrar deneme.
13. Kaydet ve Göreve Dön.
14. Bakım formundaki önceki bilgilerin korunduğunu doğrulama.
15. Arıza ve servis görevinde aynı akışı doğrulama.
16. Uygulamayı yeniden açtıktan sonra kaydedilmiş dosyaların korunduğunu doğrulama.
17. Onaylanmış yönetici yetkisi kapsamında arıza görevinde dosya işlemlerini doğrulama.

Emülatörün kamera veya dosya seçme özellikleriyle ilgili sınırlılıklar varsa raporla.

Gerçek cihaz doğrulaması yapılmadıysa bunu açıkça belirt.

## 46. PDD modül dokümantasyonu

Aşağıdaki dizini oluştur:

`docs/modules/photo-document-management/`

En az şu belgeleri hazırla:

- `01-photo-document-management-overview.md`
- `02-photo-document-management-functional-requirements.md`
- `03-photo-document-management-business-rules.md`
- `04-photo-document-management-api-contract.md`
- `05-photo-document-management-database-mapping.md`
- `06-photo-document-management-test-results.md`
- `07-photo-document-management-design-decisions.md`

Dosya saklama ve güvenlik mimarisi kapsamlı açıklama gerektiriyorsa ayrı teknik doküman ekle.

Ayrıca mevcut belgeleri gerektiği ölçüde güncelle:

- README.
- Prompt indeksi.
- Gereksinim izlenebilirlik matrisi.
- ERD.
- Veri sözlüğü.
- Migration belgeleri.
- Navigasyon mimarisi.
- API dokümantasyonu.
- Yetkilendirme belgeleri.

Mevcut gereksinim kimliklerini değiştirme.

Yeni gereksinim gerekiyorsa mevcut numaralandırma yaklaşımına uygun olarak ekle.

Her gereksinimin ilgili kod, endpoint, veritabanı yapısı ve testlerle ilişkisini göster.

## 47. Bu aşamada kapsam dışı işlemler

Aşağıdaki modülleri geliştirme:

- Malzeme Yönetimi.
- İşlem Özeti.
- Müşteri İmzası.
- Yönetici Onayı.
- PDF rapor üretimi.
- Şirket genelinde belge arşivi.
- Tam çevrimdışı senkronizasyon.
- CRM entegrasyonu.
- iOS derleme ve cihaz doğrulaması.

Mevcut ekranlardaki gelecekte geliştirilecek alanları bozma.

Henüz geliştirilmemiş işlevleri tamamlanmış gibi gösterme.

## 48. Sistem kaynakları ve süreç yönetimi

Proje sahibinin bilgisayarında gereksiz süreçler başlatma.

- Emülatörü otomatik başlatma.
- Emülatörde otomatik giriş yapma.
- Otomatik klavye veya dokunma işlemleri gerçekleştirme.
- Appium veya Selenium ile cihaz etkileşimi gerçekleştirme.
- Kullanıcının açık uygulamalarını kapatma.
- Ana PostgreSQL hizmetini durdurma.

Backend testleri için gerekiyorsa geçici süreçleri kontrollü şekilde başlat.

Yalnızca kendi başlattığın süreçlerin PID bilgilerini takip et.

Testler başarılı veya başarısız olsa da kendi başlattığın geçici süreçleri kapat.

8082 portunu geliştirme öncesinde ve sonrasında kontrol et.

Mevcut kullanıcı süreçlerini izinsiz sonlandırma.

## 49. Git ve güvenlik kuralları

Git commit veya push gerçekleştirme.

GitHub gönderimi proje sahibinin açık talebiyle yapılacaktır.

Aşağıdaki verileri Git kapsamına alma:

- Gerçek kullanıcı dosyaları.
- Geçici fotoğraflar.
- Yüklenen belgeler.
- Gizli anahtarlar.
- JWT tokenları.
- Veritabanı parolaları.
- Yerel gizli yapılandırmalar.
- Geçici test depolama dizinleri.

Gerekirse `.gitignore` dosyasını güvenli depolama yaklaşımına uygun şekilde güncelle.

Mevcut kullanıcı değişikliklerini silme veya geri alma.

## 50. Geliştirme öncesi karar ve onay noktası

İlk olarak bu promptu arşivle ve mevcut sistemi incele.

Kodlama öncesinde aşağıdaki konularda kısa teknik değerlendirme sun:

1. Mevcut fotoğraf tablosunun yeterliliği ve belge veri modeli.
2. Dosya içeriklerinin saklanacağı yer ve ileride canlı ortama geçiş yaklaşımı.
3. Desteklenen dosya türleri, dosya boyutu ve toplam depolama sınırları.
4. Dosya kayıt yaşam döngüsü ve Kaydet ve Göreve Dön davranışı.
5. Dosya silme, kayıt geçmişi ve zorunlu kanıt ilişkileri.
6. Fotoğraf metaverisi ve gizlilik yaklaşımı.
7. Mevcut rol yetkileriyle uyumluluk.
8. Gerekli Flyway migration değişiklikleri.

Her konu için mevcut durum, önerilen çözüm ve gerekçe sun.

Belirsiz veya yeni iş kuralları için proje sahibinin onayını bekle.

Onay alınmadan önemli veri modeli değişiklikleri, yeni depolama politikası veya yetki genişletmesi gerçekleştirme.

## 51. Nihai geliştirme raporu

Onaylanan geliştirmeler tamamlandığında aşağıdaki başlıklarla sonuç raporu hazırla:

1. Tamamlanan işlevler.
2. Oluşturulan dosyalar.
3. Güncellenen dosyalar.
4. Backend API endpointleri.
5. Dosya saklama mimarisi.
6. Veritabanı değişiklikleri.
7. Flyway migration durumu.
8. Kamera ve galeri entegrasyonu.
9. Belge yükleme ve görüntüleme.
10. Dosya güvenliği.
11. Yetkilendirme ve organizasyon izolasyonu.
12. Bakım İşlemi entegrasyonu.
13. Arıza ve Servis İşlemi entegrasyonu.
14. Backend test sonuçları.
15. Flutter test sonuçları.
16. Flutter analyze sonucu.
17. Regresyon testleri.
18. Stitch tasarım uyarlamaları.
19. PDD dokümantasyonu.
20. Yerel test verileri.
21. Bilinen sınırlılıklar.
22. Sonraki aşamaya bırakılan işlemler.
23. Süreç ve port kontrolü.
24. Manuel doğrulama adımları.
25. PDD-013 tamamlanma durumu.

Otomatik test sonuçlarıyla manuel cihaz kabulünü birbirinden ayır.

Bütün işlemler tamamlandığında dur ve proje sahibinin onayını bekle.