# PDD-009 – ELEVORA Mobile Görevlerim Ekranı ve Görev Listeleme Modülünün Geliştirilmesi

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
- Backend kimlik doğrulama altyapısı.
- Flutter giriş ekranı.
- Bağımsız mobil kimlik doğrulama.
- Saha personeli ana sayfası.
- Sabit alt navigasyon altyapısı.
- Ana sayfa backend veri bağlantısı.
- Ortak Flutter bileşenleri.
- Rol tabanlı yönlendirme.
- Şirket bazlı veri izolasyonu.

Bu aşamada saha personelinin kendisine atanmış bütün bakım, arıza ve servis görevlerini görüntüleyebileceği, arayabileceği, filtreleyebileceği ve sıralayabileceği Görevlerim ekranı geliştirilecektir.

Bu ekran yalnızca görsel bir prototip olmayacaktır. Mevcut bağımsız mobil backend ve PostgreSQL veritabanıyla çalışacaktır.

## 2. PDD çalışma kuralları

Geliştirmeye başlamadan önce:

- AGENTS.md dosyasını oku.
- Mevcut PDD belgelerini incele.
- PDD-008 kapsamında oluşturulan ana sayfa altyapısını incele.
- Mevcut görev tablosunu ve ilişkili tabloları incele.
- Mevcut görev durumlarını, görev türlerini ve öncelik değerlerini incele.
- Ortak Flutter bileşenlerini incele.
- Mevcut API sözleşmelerini incele.
- Kimlik doğrulama ve yetkilendirme altyapısını incele.
- Mevcut testleri ve izlenebilirlik matrisini incele.

Bu promptu hiçbir özetleme, kısaltma veya yeniden yazma yapmadan aşağıdaki dosyaya kaydet:

`prompts/Modules/Tasks/009-task-list-and-filtering.md`

PDD prompt indeksini güncelle.

Sana ayrıca Stitch ile oluşturduğum Görevlerim ekranı tasarım görselini vereceğim.

Bu görseli geliştirme sırasında referans olarak kullan.

Stitch tasarım promptunu ve tasarım görselini bu aşamada PDD arşivine ekleme. Bunlar proje sonunda ayrı bir çalışma kapsamında arşivlenecektir.

Geliştirme sırasında alınan yeni iş kuralı kararlarını ve kullanıcı tarafından verilen onayları ilgili PDD belgelerine kaydet.

Mevcut mimariyi koru. Gereksiz mimari değişiklikler gerçekleştirme.

## 3. Geliştirmenin kapsamı

Bu aşamada aşağıdaki işlevleri geliştir:

- Görevlerim ana ekranı.
- Dinamik görev listeleme.
- Görev arama.
- Görev durumuna göre hızlı filtreleme.
- Gelişmiş filtreleme paneli.
- Görev sıralama.
- Görev sayılarının hesaplanması.
- Sayfalama.
- Görev kartları.
- Görev öncelik ve durum etiketleri.
- Bakım kontrol listesi ilerleme gösterimi.
- Gecikmiş görevlerin gösterimi.
- Ana sayfadan filtrelenmiş görev listesine yönlendirme.
- Mevcut sabit alt navigasyonla entegrasyon.
- Yükleniyor, hata ve boş liste durumları.
- Backend API altyapısı.
- Otomatik testler.
- PDD dokümantasyonu.

Görev Detayı, Bakım İşlemi, Arıza Müdahalesi, Takvim, Müşteri Detayı ve diğer modüllerin kapsamlı geliştirmesine henüz başlama.

## 4. Görsel referans ve tasarım bütünlüğü

Verilen Stitch tasarım görselini temel görsel referans olarak kullan.

Görseldeki aşağıdaki özellikleri mümkün olduğunca koru:

- Genel ekran yerleşimi.
- Sayfa başlığı.
- Arama alanı.
- Filtreleme bileşenleri.
- Görev kartlarının yerleşimi.
- Durum ve öncelik etiketleri.
- Renkler.
- Tipografi.
- İkonlar.
- Kartlar arasındaki boşluklar.
- Sabit üst uygulama çubuğu.
- Sabit alt navigasyon çubuğu.

Ancak tasarım görselinde eksik bırakılmış işlevleri bu promptta belirtilen gereksinimlere göre tamamla.

Görselde bulunan hatalı, gereksiz, okunabilirliği azaltan veya mevcut uygulamanın tasarım sistemiyle çelişen bileşenleri körü körüne kopyalama.

Gerekli küçük kullanılabilirlik iyileştirmelerini gerçekleştir ve bunları sonuç raporunda gerekçeleriyle belirt.

Yeni bir kurumsal tasarım sistemi oluşturma.

Giriş ekranı ve ana sayfayla görsel bütünlüğü koru.

Stitch görselini tek bir resim olarak uygulamaya yerleştirme. Bütün bileşenleri gerçek Flutter widget'larıyla geliştir.

## 5. Kurumsal tasarım standartları

Mevcut ELEVORA Mobile renk paletini koru:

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

Bütün kullanıcı arayüzü metinleri Türkçe olmalıdır.

390 × 844 mantıksal piksel referans boyutunu dikkate al ancak sabit ekran boyutuna bağımlı bir yerleşim oluşturma.

Farklı Android ve iOS ekran boyutlarına uyumlu bir yapı geliştir.

## 6. Genel ekran yerleşimi

Görevlerim ekranı aşağıdaki bölümlerden oluşmalıdır:

1. Mevcut sabit üst uygulama çubuğu.
2. Sayfa başlığı ve açıklaması.
3. Görev arama alanı.
4. Gelişmiş filtreleme butonu.
5. Yatay kaydırılabilir hızlı durum filtreleri.
6. Bulunan görev sayısı ve sıralama alanı.
7. Aktif filtrelerin özeti.
8. Dinamik görev listesi.
9. Sayfalama ve ek kayıt yükleme alanı.
10. Mevcut sabit alt navigasyon çubuğu.

Görev listesi dikey olarak kaydırılabilir olmalıdır.

Üst uygulama çubuğu ve alt navigasyon çubuğu sabit kalmalıdır.

Bütün görev kartlarını tek ekrana sığdırmak için kartları veya metinleri küçültme.

Son görev kartının alt navigasyon çubuğunun altında kalmasını engelle.

Masaüstü tablo görünümü veya yan menü kullanma.

## 7. Ortak üst uygulama çubuğu

PDD-008 kapsamında oluşturulan ortak üst uygulama çubuğunu yeniden kullan.

Üst uygulama çubuğunda:

- Mevcut ELEVORA logosu.
- Mobile ürün tanımlaması.
- Bildirim ikonu.
- Gerçek okunmamış bildirim sayısı.

bulunmalıdır.

Bildirim sayısını sabit olarak yazma.

Okunmamış bildirim yoksa rozet gösterme.

Görevlerim ekranı ana navigasyon ekranlarından biri olduğu için geri dönüş oku veya hamburger menü ekleme.

Ana sayfa ve Görevlerim ekranı için birbirinden bağımsız, tekrarlanan AppBar uygulamaları oluşturma.

## 8. Sayfa başlığı

Sayfa başlığı:

“Görevlerim”

Alt açıklama:

“Size atanan bakım, arıza ve servis görevlerini takip edin.”

Tasarım referansına uygun, sade ve kompakt bir başlık alanı oluştur.

Başlık koyu lacivert, açıklama metni ikincil metin renginde olmalıdır.

Gereksiz büyük başlık alanları oluşturarak görev listesinin kullanılabilir alanını azaltma.

## 9. Görev arama alanı

Arama alanının yer tutucu metni:

“Görev, müşteri veya asansör ara...”

Arama aşağıdaki alanları mevcut veri modelinin desteklediği ölçüde kapsamalıdır:

- Görev numarası.
- Görev başlığı.
- Görev açıklaması.
- Müşteri adı.
- Asansör adı veya numarası.
- Adres.
- Konum.

Arama işlemi backend üzerinden gerçekleştirilmelidir.

Yalnızca ekranda yüklü olan görevler içerisinde arama yapma.

Arama sırasında:

- Büyük ve küçük harf farklılıklarını uygun şekilde yönet.
- Türkçe karakterleri destekle.
- Başlangıç ve bitiş boşluklarını temizle.
- Boş arama metnini geçerli bir filtresiz sorgu olarak değerlendir.
- Kullanıcının her tuş vuruşunda gereksiz API isteği oluşturma.

Yaklaşık 350 milisaniyelik debounce mekanizması kullan.

Arama alanında metin bulunduğunda aramayı temizlemek için bir temizleme ikonu göster.

Birden fazla asenkron arama isteği oluştuğunda eski isteğin sonucu yeni aramanın sonucunu ezmemelidir.

Arama değiştiğinde sayfalama başlangıç konumuna dönmelidir.

## 10. Hızlı durum filtreleri

Arama alanının altında yatay kaydırılabilir durum filtreleri oluştur.

Filtreler:

- Tümü
- Bekleyen
- Devam Eden
- Onay Bekleyen
- Tamamlanan

Varsayılan seçili filtre Tümü olmalıdır.

Her filtrede ilgili görev sayısını dinamik olarak göster.

Örnek:

- Tümü (12)
- Bekleyen (4)
- Devam Eden (2)
- Onay Bekleyen (2)
- Tamamlanan (4)

Bu sayıları sabit olarak kullanma.

Seçili filtre koyu lacivert arka plana ve beyaz metne sahip olmalıdır.

Pasif filtreler beyaz arka planlı ve hafif kenarlıklı olmalıdır.

Filtreler ekrana sığmadığında yatay olarak kaydırılabilmelidir.

Filtreleri birden fazla satıra bölme.

İptal edilen görevler ve düzeltme bekleyen görevler gelişmiş filtreleme panelinden erişilebilir olmalıdır.

## 11. Görev durumlarının eşlenmesi

PDD-008 kapsamında onaylanan günlük özet iş kurallarını koru.

Ana sayfadaki özet grupları ile Görevlerim ekranındaki ayrıntılı durum filtrelerinin farklı amaçlara hizmet ettiğini dikkate al.

Görevlerim ekranı için aşağıdaki mantığı mevcut veritabanı durum değerleriyle eşleştir:

| Gerçek görev durumu | Görevlerim filtre grubu |
|---|---|
| Açık | Bekleyen |
| Atanmış | Bekleyen |
| Düzeltme bekleyen | Bekleyen |
| Devam eden | Devam Eden |
| Sorunu süren | Devam Eden |
| Onay bekleyen | Onay Bekleyen |
| Tamamlanan | Tamamlanan |
| Kapatılan | Tamamlanan |
| İptal edilen | İptal Edildi |

Görev kartında mümkün olduğunca gerçek görev durumunun Türkçe karşılığını göster.

Örneğin düzeltme bekleyen görev, Bekleyen filtre grubuna dahil olabilir ancak kart üzerinde “Düzeltme Bekliyor” olarak gösterilmelidir.

Ana sayfada Onay Bekleyen görevlerin Bekleyen özet grubuna dahil edilmesiyle ilgili daha önce onaylanan kuralı değiştirme.

Ana sayfadaki Bekleyen kartından yapılan yönlendirmede bu özet grubuna dahil olan görevlerin tamamı görüntülenebilmelidir.

Görevlerim ekranındaki Tümü filtresi iptal edilenler dahil giriş yapan personele ait erişilebilir bütün görevleri kapsamalıdır.

Durum eşlemelerini merkezi ve tekrar kullanılabilir bir yapıda tut.

Mevcut enum değerlerini incelemeden yeni enum değerleri oluşturma.

Veritabanı durumlarıyla ilgili bir uyumsuzluk veya yeni iş kuralı gereksinimi bulunursa kullanıcı onayını al.

## 12. Görev öncelikleri

PDD-008 kapsamında onaylanan Yüksek ve Kritik öncelik mantığını koru.

Mevcut veri modelindeki öncelik değerlerini kullan.

- Kritik: Kırmızı.
- Yüksek: Turuncu.
- Normal: Gri.
- Mevcut modelde başka öncelikler bulunuyorsa uygun ve tutarlı bir görsel karşılık kullan.

Stitch görselinde bulunan “Acil” ifadesini mevcut Kritik öncelik değerinden bağımsız yeni bir veritabanı değeri olarak oluşturma.

Uygulama genelinde mevcut öncelik isimlendirmesini koru.

Görev durumu ile görev önceliği birbirinden bağımsız olarak gösterilmelidir.

Kritik bir görev aynı zamanda Bekliyor, Devam Ediyor veya Onay Bekliyor durumunda olabilir.

## 13. Görev sıralama

Görev listesinin üst bölümünde bulunan kayıt sayısını ve seçili sıralama yöntemini göster.

Örnek:

“12 görev bulundu”

“Önceliğe Göre”

Sıralama seçenekleri:

1. Önceliğe Göre.
2. En Yakın Planlanan Tarih.
3. En Yeni Atanan.
4. En Eski Atanan.

Varsayılan sıralama Önceliğe Göre olmalıdır.

Varsayılan sıralamada aktif kritik görevler ilk sırada, aktif yüksek öncelikli görevler sonraki sırada gösterilmelidir.

Tamamlanmış, kapatılmış veya iptal edilmiş kritik görevler aktif kritik görevlerle aynı aciliyet grubunda değerlendirilmemelidir.

Aynı önceliğe sahip görevler için planlanan tarih ve görev kimliği gibi tutarlı ikincil sıralama alanları kullan.

Planlanan tarihi bulunmayan görevlerin sıralama davranışını belirle ve belgele.

Atanma tarihine göre sıralamada gerçek atanma tarihini kullan.

Mevcut veri modelinde atanma tarihi bulunmuyorsa oluşturulma tarihini sessizce atanma tarihi olarak kullanma. Sınırlılığı raporla.

Sıralama backend üzerinde gerçekleştirilmelidir.

Sayfalama kullanılırken sıralama bütün sonuç kümesine uygulanmalıdır.

## 14. Görev kartları

Görevleri dinamik olarak büyüyebilen dikey kart listesi şeklinde göster.

Mevcut ana sayfa görev kartı bileşenlerini incele.

Ortak bileşenlerin yeniden kullanılabileceği yerlerde yeni ve tekrarlanan widget'lar oluşturma.

Her görev kartında mevcut veri modelinin desteklediği ölçüde aşağıdaki bilgiler bulunmalıdır:

- Görev türü ikonu.
- Görev başlığı.
- Benzersiz görev numarası.
- Görev önceliği.
- Görev durumu.
- Müşteri adı.
- Asansör bilgisi.
- Kısa görev açıklaması.
- Planlanan tarih.
- Planlanan saat.
- Konum.
- Gecikme bilgisi.
- Görev detayına geçiş oku.

Kartların özellikleri:

- Beyaz arka plan.
- 12–16 piksel köşe yuvarlaklığı.
- Hafif kenarlık.
- Okunabilir metin hiyerarşisi.
- Tutarlı ikonlar.
- Dengeli iç boşluklar.
- Kartlar arasında yaklaşık 12 piksel boşluk.

Kartın tamamı dokunulabilir olmalıdır.

Uzun müşteri adları, asansör adları ve açıklamalar ekran taşmasına neden olmamalıdır.

Eksik veriler için sahte müşteri, asansör veya adres bilgisi üretme.

Gereksiz butonlarla görev kartlarını karmaşık hale getirme.

Görev başlatma, tamamlama, düzenleme ve yönetici onayına gönderme işlemleri bu aşamada görev kartlarına eklenmemelidir.

## 15. Kritik ve yüksek öncelikli görev kartları

Kritik görevler diğer görevlerden kolayca ayırt edilebilmelidir.

Kritik görev kartında:

- İnce kırmızı sol kenar vurgusu.
- Kritik öncelik etiketi.
- Görev türüne uygun ikon.
- Görev durumu etiketi.
- Görevi Görüntüle bağlantısı veya uygun yön oku.

bulunmalıdır.

Kartın tamamını kırmızı renkle doldurma.

Yüksek öncelikli görevlerde turuncu vurgu kullan.

Yüksek öncelikli görevler kritik görevlerden görsel olarak ayrılmalıdır.

Öncelik bilgisi yalnızca renk ile ifade edilmemelidir.

## 16. Gecikmiş görevlerin gösterilmesi

Görevlerim ekranına işlevsel bir gecikme göstergesi ekle.

Mevcut veri modelinde planlanan bitiş zamanı veya son tamamlanma zamanı gibi bir teslim sınırı bulunuyorsa bu sınırı kullan.

Bu zaman geçmişse ve görev tamamlanmamış, kapatılmamış veya iptal edilmemişse uygun koşullarda “Gecikti” etiketi göster.

Onay bekleyen görevlerin gecikme davranışında mevcut iş kurallarını dikkate al.

Yalnızca planlanan başlangıç zamanı bulunuyorsa başlamış fakat henüz tamamlanmamış her görevi otomatik olarak gecikmiş kabul etme.

Gerekirse “Planlanan başlangıç geçti” gibi daha doğru bir bilgilendirme kullan.

Gecikme işaretini görev durumundan ve önceliğinden bağımsız hesapla.

Şirketin saat dilimini ve PDD-008 kapsamında kabul edilen tarih hesaplama yaklaşımını kullan.

Gecikme bilgisini yeni bir görev durumu olarak veritabanına kaydetme.

Mevcut iş kuralları yeterli değilse kullanıcı onayı almadan yeni gecikme politikası oluşturma.

## 17. Bakım kontrol listesi ilerlemesi

Devam eden ve kontrol listesi bulunan bakım görevlerinde gerçek kontrol listesi ilerlemesini göster.

Örnek:

“Bakım kontrol listesi: 6/10”

“%60”

Turkuaz renkli yatay ilerleme çubuğu kullan.

İlerleme bilgisi mevcut kontrol listesi, kontrol listesi maddeleri ve kontrol listesi cevapları tablolarından elde edilmelidir.

Mevcut veri modelindeki geçerli ve tamamlanmış cevap tanımını esas al.

Aynı kontrol maddesinin birden fazla cevap kaydı bulunması ilerleme sayısını hatalı artırmamalıdır.

Toplam madde sayısı sıfır olduğunda hesaplama hatası oluşmamalıdır.

Kontrol listesi bulunmayan görevlerde ilerleme alanını gösterme.

Henüz kontrol listesi modülü geliştirilmemişse sabit yüzde veya sahte tamamlanma bilgisi gösterme.

Kontrol listesi doldurma ekranını bu aşamada geliştirme.

## 18. Yönetici onayı bekleyen görevler

Onay bekleyen görevleri tamamlanan görevlerden ayrı göster.

Kart üzerinde:

“Onay Bekliyor”

durum etiketi kullanılmalıdır.

Mevcut kayıtlar görevin yönetici onayına gönderildiğini doğruluyorsa aşağıdaki bilgilendirme gösterilebilir:

“İşlem yönetici onayına gönderildi.”

Açık turkuaz arka planlı sade bir bilgilendirme bileşeni kullan.

Düzeltme bekleyen görevlerde uygun bir durum etiketi göster.

Gerçek düzeltme açıklaması mevcutsa yetkili kullanıcıya gösterilebilir.

Henüz onay veya düzeltme işlemlerini gerçekleştirecek ekranları geliştirme.

## 19. Tamamlanan ve iptal edilen görevler

Tamamlanan görevlerde yeşil durum etiketi kullan.

Gerçek tamamlanma tarihi bulunuyorsa göster.

“Yönetici tarafından onaylandı.” ifadesini yalnızca gerçek bir onay kaydı bulunduğunda göster.

Tamamlanmış olmak ile yönetici tarafından onaylanmış olmak arasındaki farkı koru.

İptal edilen görevlerde gri durum etiketi kullan.

İptal edilen görevlerin geçmiş bilgileri görüntülenebilir olmalıdır.

Tamamlanan, kapatılan ve iptal edilen görevlerde aktif müdahale işlemleri sunma.

## 20. Gelişmiş filtreleme paneli

Arama alanının sağ tarafında ayrı bir filtreleme butonu oluştur.

Filtreleme butonuna dokunulduğunda ekranın altından açılan modal Bottom Sheet kullan.

Panel başlığı:

“Görevleri Filtrele”

Panelde aşağıdaki filtreleme alanları bulunmalıdır:

### Görev Türü

- Tümü.
- Periyodik Bakım.
- Arıza Müdahalesi.
- Servis Kontrolü.
- Mevcut veri modelinde bulunan diğer geçerli görev türleri.

### Görev Durumu

- Bekliyor.
- Devam Ediyor.
- Onay Bekliyor.
- Düzeltme Bekliyor.
- Tamamlandı.
- İptal Edildi.

### Öncelik

- Normal.
- Yüksek.
- Kritik.
- Mevcut veri modelinde bulunan diğer geçerli öncelikler.

### Tarih Aralığı

- Bugün.
- Bu Hafta.
- Bu Ay.
- Tüm Tarihler.
- Özel Tarih Aralığı.

Özel tarih aralığında başlangıç ve bitiş tarihi seçilebilmelidir.

Başlangıç tarihi bitiş tarihinden sonra olamaz.

Tarih filtreleri varsayılan olarak görevin planlanan başlangıç tarihini esas almalıdır.

Şirketin saat dilimini kullan.

### Müşteri

Aranabilir müşteri seçim alanı oluştur.

Yalnızca giriş yapan personelin erişebildiği görevlerle ilişkili müşterileri listele.

Başka şirketlerin müşterilerini veya yetkisiz müşteri bilgilerini gösterme.

### Panel işlemleri

Panelin alt bölümünde:

- Filtreleri Temizle.
- Filtreleri Uygula.

butonları bulunmalıdır.

Filtreleri Uygula butonu koyu lacivert arka planlı olmalıdır.

Filtreleri Temizle butonu ikincil, kenarlıklı bir buton olmalıdır.

Panel içerisinde yapılan geçici değişiklikler Filtreleri Uygula işlemine kadar ana listeyi değiştirmemelidir.

Panel uygulanmadan kapatılırsa önceki filtreler korunmalıdır.

Filtreleme paneli farklı ekran boyutlarında ve klavye açıkken kullanılabilir olmalıdır.

## 21. Filtrelerin birlikte çalışması

Arama, hızlı durum filtreleri, gelişmiş filtreler ve sıralama birlikte çalışmalıdır.

Farklı filtre kategorileri birlikte uygulandığında AND mantığı kullanılmalıdır.

Aynı kategoride birden fazla seçim yapılabiliyorsa OR mantığı kullanılmalıdır.

Hızlı durum filtreleri ile gelişmiş durum filtreleri arasında çelişen iki bağımsız filtre kaynağı oluşturma.

Her iki bileşeni ortak filtre durumuyla yönet.

Aktif gelişmiş filtre sayısını filtreleme ikonunda küçük bir göstergeyle belirt.

Aktif filtreleri uygun olduğunda kaldırılabilir küçük etiketler şeklinde göster.

Filtreler temizlendiğinde:

- Arama metni temizlenebilmeli.
- Durum filtresi Tümü değerine dönebilmeli.
- Gelişmiş filtreler varsayılan değerlerine dönebilmeli.
- Sayfalama başlangıç konumuna dönebilmeli.

Filtre temizleme işleminin davranışını kullanıcı açısından anlaşılır ve tutarlı hale getir.

## 22. Görev sayıları

Hızlı durum filtrelerindeki görev sayılarını backend üzerinden hesapla.

Filtre sayaçları:

- Giriş yapan personelin yetkili olduğu görevlerden hesaplanmalıdır.
- Arama ve durum dışındaki aktif gelişmiş filtreleri dikkate almalıdır.
- Seçili durum filtresinden bağımsız olarak ilgili durum gruplarının sayılarını göstermelidir.
- Yalnızca mevcut sayfada yüklenmiş kayıtları saymamalıdır.

“Görev bulundu” bilgisi bütün aktif filtrelerin uygulanmasından sonra elde edilen toplam kayıt sayısını göstermelidir.

Liste sayfalı olsa bile toplam kayıt sayısı doğru olmalıdır.

İptal edilen görevlerin Tümü filtresine dahil olması nedeniyle hızlı filtre sayılarının toplamının Tümü sayısına her durumda eşit olmayabileceğini dikkate al.

## 23. Sayfalama ve performans

Görev sayısının zamanla artacağını dikkate al.

Bütün görevleri tek API isteğiyle sınırsız şekilde yükleme.

Backend üzerinde sayfalama uygula.

Mevcut API standartları farklı bir yaklaşım gerektirmiyorsa:

- İlk sayfa: 0.
- Varsayılan sayfa boyutu: 20.
- Maksimum sayfa boyutu: 100.

Flutter tarafında kullanıcı listenin sonuna yaklaştığında sonraki sayfayı yükle.

Yeni kayıtlar mevcut listenin sonuna eklenmelidir.

Aynı sayfanın eş zamanlı olarak birden fazla kez yüklenmesini engelle.

Görev kimliklerine göre mükerrer kayıtların oluşmasını engelle.

Son sayfaya ulaşıldığında gereksiz API isteği gönderme.

Arama, filtreleme veya sıralama değiştiğinde mevcut sayfalama durumunu sıfırla.

Sonraki sayfanın yüklenmesi başarısız olduğunda mevcut görevleri kaybetme.

Listenin altında uygun bir hata ve tekrar deneme bileşeni göster.

Backend sorgularında gereksiz N+1 sorgu problemlerinden kaçın.

Mevcut indeksleri incele.

Gerekli olmayan veritabanı indeksleri veya migration dosyaları oluşturma.

## 24. Ana sayfayla entegrasyon

PDD-008 kapsamında oluşturulan ana sayfadaki yönlendirmeleri Görevlerim ekranıyla bağla.

Aşağıdaki işlemler çalışmalıdır:

- Toplam Görev kartı → Bugünkü görevler.
- Bekleyen kartı → Bugünkü bekleyen özet grubundaki görevler.
- Devam Eden kartı → Bugünkü devam eden görevler.
- Tamamlanan kartı → Bugünkü tamamlanan görevler.
- Acil ve Öncelikli Görevler bölümündeki Tümünü Gör → Aktif Yüksek ve Kritik görevler.
- Bugünkü Görevler bölümündeki Tümünü Gör → Bugünkü görevler.
- Hızlı İşlemler bölümündeki Görevlerim → Varsayılan görev listesi.

Ana sayfadaki özet kartlarının filtreleri PDD-008 kapsamında kabul edilen iş kurallarıyla birebir uyumlu olmalıdır.

Ana sayfada gösterilen sayı ile ilgili karta dokunulduğunda açılan görev listesinin toplam kayıt sayısı tutarlı olmalıdır.

Ana sayfadan gelen özel filtreleri kullanıcıya görünür şekilde göster.

Ana sayfadan gelen yeni bir filtreleme isteği önceki Görevlerim ekranı filtrelerini gerektiği şekilde değiştirebilmelidir.

Normal sekme geçişlerinde ise mevcut filtrelerin korunmasını sağla.

Görev Detayı ekranı henüz geliştirilmediği için görev kartlarından yapılan detay yönlendirmesini gelecekte kullanılabilecek ortak bir route veya geçici yönlendirme mekanizmasıyla hazırla.

Görev kimliğini yönlendirme parametresi olarak taşı.

Görev Detayı ekranının tamamını bu aşamada geliştirme.

## 25. Sabit alt navigasyon

PDD-008 kapsamında oluşturulan ortak navigasyon kabuğunu yeniden kullan.

Sekmeler:

1. Ana Sayfa.
2. Görevler.
3. Takvim.
4. Müşteriler.
5. Ayarlar.

Görevlerim ekranında Görevler sekmesi aktif olmalıdır.

Mevcut navigasyon çubuğunun:

- Yüksekliğini.
- Renklerini.
- İkonlarını.
- Yazı boyutlarını.
- Boşluklarını.
- Sekme sıralamasını.

gereksiz şekilde değiştirme.

Görevlerim ekranına özel ikinci bir alt navigasyon oluşturma.

Kullanıcı başka bir sekmeye geçip Görevlerim ekranına döndüğünde mümkün olduğu ölçüde:

- Arama metni.
- Aktif filtreler.
- Sıralama tercihi.
- Yüklenmiş görevler.
- Liste kaydırma konumu.

korunmalıdır.

Kullanıcı oturumdan çıktığında bu durumlar temizlenmelidir.

Farklı kullanıcıyla giriş yapıldığında önceki kullanıcının görevleri veya filtrelenmiş verileri görüntülenmemelidir.

Asansörler için ayrı bir alt navigasyon sekmesi oluşturma.

## 26. Backend API geliştirmesi

Mevcut backend katmanlı mimarisini koru.

Öncelikle mevcut görev tablolarını, ilişkileri, entity sınıflarını ve dashboard sorgularını incele.

Görev listeleme için mevcut bir endpoint bulunmuyorsa mevcut API standartlarına uygun bir endpoint oluştur.

Önerilen endpoint:

`GET /api/tasks`

Önerilen sorgu parametreleri:

- search
- status
- priority
- type
- customerId
- dateFrom
- dateTo
- sort
- page
- size

Mevcut proje isimlendirme standartlarıyla uyumlu olacak şekilde parametre isimlerini belirle ve API sözleşmesinde belgele.

Gerektiğinde durum ve öncelik filtrelerinde çoklu değer desteği sağla.

API yanıtı aşağıdaki bilgileri sağlayabilmelidir:

- Görev kayıtları.
- Toplam kayıt sayısı.
- Mevcut sayfa.
- Sayfa boyutu.
- Toplam sayfa sayısı.
- Sonraki sayfanın bulunup bulunmadığı.
- Hızlı durum filtrelerinin sayaçları.

Görev kayıtlarında mevcut veri modelinin desteklediği ölçüde:

- Görev kimliği.
- Görev numarası.
- Görev başlığı.
- Görev türü.
- Görev durumu.
- Öncelik.
- Müşteri bilgisi.
- Asansör bilgisi.
- Açıklama.
- Planlanan başlangıç ve bitiş bilgileri.
- Konum.
- Kontrol listesi ilerlemesi.
- Gecikme bilgisi.
- Tamamlanma bilgisi.
- Onay bilgisi.

bulunmalıdır.

Entity nesnelerini doğrudan API yanıtı olarak döndürme.

DTO ve mapper katmanlarını kullan.

Gerektiğinde görevlerle ilişkili yetkili müşteri seçeneklerini sağlayan ayrı bir filtre seçenekleri endpointi oluştur.

Mevcut endpointleri gereksiz şekilde değiştirme.

Dashboard ve görev listeleme sorgularında ortak iş kurallarının tutarlı olmasını sağla.

## 27. Flutter veri erişim mimarisi

Mevcut Flutter katmanlı mimarisini koru.

Görevler modülünde gerekli olan:

- Model sınıfları.
- Filtre modeli.
- Sayfalama modeli.
- Service sınıfı.
- Repository sınıfı.
- Provider veya mevcut durum yönetimi sınıfı.
- Ekran bileşenleri.
- Ortak widget'lar.

oluşturulmalı veya mevcut yapılar genişletilmelidir.

UI içerisinde doğrudan HTTP isteği gerçekleştirme.

Arama, filtreleme, sıralama ve sayfalama durumlarını tek bir tutarlı durum yönetimi yapısında yönet.

Mevcut HTTP istemcisini, token yenileme mekanizmasını ve hata yönetimini yeniden kullan.

Gereksiz yeni state management paketleri ekleme.

TextEditingController, ScrollController, debounce mekanizmaları ve diğer kaynakları uygun şekilde dispose et.

Asenkron işlemler tamamlandığında artık kullanılmayan ekranların durumunu güncellemeye çalışma.

## 28. Rol tabanlı erişim ve güvenlik

Görevlerim ekranı saha personeline aittir.

Mevcut roller:

- COMPANY_ADMIN.
- FIELD_PERSONNEL.

Bu aşamada FIELD_PERSONNEL rolü için görev listeleme işlevini geliştir.

Şirket yöneticisinin mevcut giriş akışını ve geçici ekranını bozma.

Şirket yöneticisi için kapsamlı görev yönetimi ekranı geliştirme.

Saha personeli aşağıdaki işlemleri yapamamalıdır:

- Yeni görev oluşturma.
- Başka personele görev atama.
- Görev silme.
- Şirket genelindeki bütün görevleri görüntüleme.
- Görev önceliğini değiştirme.
- Yetkisiz şekilde görev tarihini değiştirme.
- Yönetici onayı verme.

Yeni görev oluşturmak için FloatingActionButton ekleme.

Görevlerim endpointinde:

- Geçerli JWT zorunlu olmalıdır.
- Kullanıcı rolü backend üzerinde doğrulanmalıdır.
- Kullanıcının aktiflik durumu kontrol edilmelidir.
- Şirketin aktiflik durumu kontrol edilmelidir.
- Kullanıcı ve şirket kimliği doğrulanmış oturumdan alınmalıdır.
- İstemcinin gönderdiği kullanıcı veya şirket kimliğine güvenilmemelidir.
- Sorgular giriş yapan personele atanmış görevlerle sınırlandırılmalıdır.
- Başka şirketlerin görevleri, müşterileri ve asansörleri görüntülenememelidir.

Arama, filtreleme, sayfalama ve sayaç hesaplamalarının hiçbirinde veri izolasyonu ihlal edilmemelidir.

Sıralama parametrelerini izin verilen alanlarla sınırlandır.

Arama metnini doğrudan SQL sorgusuna birleştirme.

Geçersiz filtre değerlerini ve sayfalama parametrelerini uygun HTTP hata yanıtlarıyla yönet.

Hassas bilgileri loglara yazma.

## 29. Veritabanı kuralları

Mevcut `elevora_mobile_db` veritabanını kullan.

Özellikle aşağıdaki mevcut tabloları ve ilişkilerini incele:

- gorevler
- gorev_islem_gecmisi
- kullanicilar
- organizasyonlar
- kontrol_listeleri
- kontrol_listesi_maddeleri
- kontrol_listesi_cevaplari
- bakim_formlari
- ariza_mudahale_formlari
- onay_islemleri
- bildirimler

Mevcut veri modelinde müşteri ve asansör bilgilerinin nasıl temsil edildiğini incele.

CRM entegrasyonu henüz gerçekleştirilmediği için mevcut mobil veri modelinin desteklemediği müşteri ve asansör ilişkilerini kendi kararınla yeniden tasarlama.

Gereksiz yeni tablo oluşturma.

Mevcut V1, V2 ve V3 migration dosyalarını değiştirme.

Yeni migration gerçekten zorunluysa önce gerekçesini açıkla ve kullanıcı onayını al.

Yeni tablo veya sütun oluşturulması durumunda ilgili ERD, veri sözlüğü ve PDD belgelerini güncelle.

## 30. CRM entegrasyonu yasağı

Mobil uygulama bağımsız olarak geliştirilmeye devam edecektir.

Bu aşamada CRM entegrasyonu gerçekleştirme.

Aşağıdaki kaynaklara müdahale etme:

- `C:\crm Bitirme\CRM`
- `crm_system_db`
- 8081 portundaki CRM backend
- CRM kullanıcı hesapları
- CRM API endpointleri

Mevcut pasif CRM entegrasyon altyapısını silme veya etkinleştirme.

Mobil uygulama yalnızca kendi backend'i ve kendi PostgreSQL veritabanıyla çalışmalıdır.

CRM web uygulaması kapalıyken Görevlerim ekranı eksiksiz çalışabilmelidir.

## 31. Test ve demo verileri

Görevlerim ekranını doğrulamak için mevcut PDD-008 test verilerini incele.

Mevcut uygun verileri yeniden kullan.

Gerekli olduğunda kontrollü test fixture'ları oluştur.

Test verileri aşağıdaki senaryoları kapsamalıdır:

- Kritik öncelikli arıza görevi.
- Yüksek öncelikli görev.
- Normal öncelikli bakım görevi.
- Devam eden bakım görevi.
- Kontrol listesi ilerlemesi bulunan görev.
- Onay bekleyen görev.
- Düzeltme bekleyen görev.
- Tamamlanan görev.
- İptal edilen görev.
- Planlanan tarihi geçmiş görev.
- Gelecekteki görev.
- Başka personele atanmış görev.
- Başka şirkete ait görev.
- Birden fazla sayfaya yayılabilecek görev sayısı.

Otomatik test verilerini izole test veritabanında oluştur.

Yerel geliştirme veritabanında demo veri gerekiyorsa açıkça çalıştırılan, kontrollü ve tekrar çalıştırılabilir bir yöntem kullan.

Mevcut gerçek kullanıcıların verilerini değiştirme.

Mevcut test hesaplarının parolalarını değiştirme.

Üretim ortamında otomatik demo veri oluşturma.

Stitch görselindeki örnek kayıtları doğrudan Flutter ekranına sabit olarak yazma.

## 32. Yükleniyor, hata ve boş durumlar

Aşağıdaki durumları destekle:

- İlk yükleme.
- Arama sonucu yükleniyor.
- Filtreleme sonucu yükleniyor.
- Sonraki sayfa yükleniyor.
- Görevler başarıyla yüklendi.
- Kullanıcıya henüz görev atanmamış.
- Arama sonucunda görev bulunamadı.
- Seçili filtrelere uygun görev bulunamadı.
- Backend bağlantı hatası.
- Sunucu hatası.
- Sonraki sayfa yükleme hatası.
- Oturum geçersiz.
- Yetkisiz erişim.

Henüz görev atanmamışsa:

“Henüz size atanmış bir görev bulunmuyor.”

Filtre sonucu boşsa:

“Görev bulunamadı”

“Seçili filtrelere uygun görev bulunmamaktadır.”

mesajlarını göster.

Uygun durumlarda Filtreleri Temizle ve Tekrar Dene işlemleri sun.

Aşağı çekerek yenileme özelliğini destekle.

Yenileme sırasında aktif arama, filtre ve sıralama tercihlerini koru.

Backend hatası oluştuğunda sabit örnek veriler göstererek hatayı gizleme.

## 33. Ortak bileşenler

Mevcut ortak bileşenleri yeniden kullan veya ihtiyaç doğrultusunda genişlet.

Gerekli bileşenler:

- Ortak görev kartı.
- Görev durum etiketi.
- Öncelik etiketi.
- Görev türü ikonu.
- Gecikme etiketi.
- Görev arama alanı.
- Hızlı durum filtresi.
- Gelişmiş filtreleme Bottom Sheet.
- Aktif filtre etiketi.
- Sıralama seçici.
- Kontrol listesi ilerleme göstergesi.
- Bilgilendirme alanı.
- Boş liste bileşeni.
- Yükleniyor bileşeni.
- Hata bileşeni.
- Sayfalama yükleme bileşeni.

Bütün ekranı tek bir büyük Dart dosyasında geliştirme.

Mevcut klasör organizasyonunu ve kod standartlarını koru.

## 34. Otomatik test gereksinimleri

Backend unit ve integration testleri ile Flutter unit ve widget testleri oluştur.

En az aşağıdaki senaryoları doğrula:

| No | Test senaryosu |
|---|---|
| 1 | Saha personelinin kendi görevlerini listeleyebilmesi |
| 2 | Başka personelin görevlerinin listelenmemesi |
| 3 | Başka şirketin görevlerinin listelenmemesi |
| 4 | Oturumsuz isteğin reddedilmesi |
| 5 | Yetkisiz rolün isteğinin reddedilmesi |
| 6 | Pasif kullanıcı erişiminin reddedilmesi |
| 7 | Pasif şirket erişiminin reddedilmesi |
| 8 | Görev numarasına göre arama |
| 9 | Müşteri adına göre arama |
| 10 | Asansör bilgisine göre arama |
| 11 | Türkçe karakterli arama |
| 12 | Boş arama metninin yönetilmesi |
| 13 | Bekleyen görev filtresi |
| 14 | Devam eden görev filtresi |
| 15 | Onay bekleyen görev filtresi |
| 16 | Tamamlanan görev filtresi |
| 17 | İptal edilen görev filtresi |
| 18 | Düzeltme bekleyen görev filtresi |
| 19 | Görev türü filtresi |
| 20 | Öncelik filtresi |
| 21 | Müşteri filtresi |
| 22 | Tarih aralığı filtresi |
| 23 | Birden fazla filtrenin birlikte uygulanması |
| 24 | Geçersiz tarih aralığının reddedilmesi |
| 25 | Kritik görevlerin öncelikli sıralanması |
| 26 | Tarihe göre sıralama |
| 27 | Atanma tarihine göre sıralama |
| 28 | Geçersiz sıralama parametresinin yönetilmesi |
| 29 | Sayfalamanın doğru çalışması |
| 30 | Maksimum sayfa boyutunun korunması |
| 31 | Mükerrer görev oluşmaması |
| 32 | Toplam görev sayısının doğru hesaplanması |
| 33 | Durum filtre sayaçlarının doğru hesaplanması |
| 34 | Kontrol listesi ilerlemesinin doğru hesaplanması |
| 35 | Sıfır kontrol maddesi durumunun yönetilmesi |
| 36 | Gecikme göstergesinin doğru hesaplanması |
| 37 | Onay bekleyen ve tamamlanan görevlerin ayrılması |
| 38 | Ana sayfadan doğru filtrelerle yönlendirme |
| 39 | Ana sayfa sayaçları ile görev listesi tutarlılığı |
| 40 | Görevler sekmesinin aktif görüntülenmesi |
| 41 | Filtreleme panelinin açılması |
| 42 | Filtrelerin uygulanması ve temizlenmesi |
| 43 | Uygulanmadan kapatılan filtre panelinin davranışı |
| 44 | Arama debounce mekanizması |
| 45 | Eski arama sonucunun yeni sonucu ezmemesi |
| 46 | Boş liste durumunun görüntülenmesi |
| 47 | Backend hatasının yönetilmesi |
| 48 | Tekrar Dene işleminin çalışması |
| 49 | Sonraki sayfa yükleme hatasının yönetilmesi |
| 50 | Aşağı çekerek yenileme |
| 51 | Sekmeler arasında filtrelerin korunması |
| 52 | Oturum kapatıldığında görev verilerinin temizlenmesi |
| 53 | Farklı ekran boyutlarında taşma oluşmaması |
| 54 | CRM kapalıyken görev listeleme |
| 55 | Mevcut giriş ve ana sayfa işlevlerinin bozulmaması |

Mevcut veri modelinde henüz desteklenmeyen işlevlere ilişkin testleri başarılı olarak raporlama.

Bu senaryoların uygulanabilirlik durumunu ve varsa engellerini belgele.

Mevcut backend ve Flutter testlerini de yeniden çalıştır.

Testleri geçirebilmek için güvenlik kontrollerini kaldırma veya iş kurallarını gevşetme.

## 35. Emülatör ve bilgisayar kaynaklarının kullanımı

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

Mevcut otomatik test kodlarını silme.

## 36. Geçici süreçlerin temizlenmesi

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

## 37. PDD dokümantasyonu

Aşağıdaki belgeleri oluştur:

`prompts/Modules/Tasks/009-task-list-and-filtering.md`

`docs/modules/tasks/01-task-list-requirements.md`

`docs/modules/tasks/02-task-list-architecture.md`

`docs/modules/tasks/03-task-list-api-contract.md`

`docs/modules/tasks/04-task-filtering-and-business-rules.md`

`docs/modules/tasks/05-task-list-implementation.md`

`docs/modules/tasks/06-task-list-test-results.md`

`docs/modules/tasks/07-task-list-manual-verification-checklist.md`

Mevcut dokümantasyon organizasyonuyla isim veya numara çakışması varsa mevcut standardı koruyarak uygun isimlendirme yap ve raporla.

Belgelerde aşağıdaki bilgiler bulunmalıdır:

- Geliştirmenin amacı.
- Geliştirme kapsamı.
- Fonksiyonel gereksinimler.
- Fonksiyonel olmayan gereksinimler.
- Mimari kararlar.
- Flutter bileşen yapısı.
- Backend veri akışı.
- API sözleşmesi.
- Arama ve filtreleme kuralları.
- Durum eşlemeleri.
- Öncelik kuralları.
- Sıralama kuralları.
- Sayfalama yaklaşımı.
- Gecikme hesaplama kuralları.
- Kontrol listesi ilerleme hesaplaması.
- Rol tabanlı erişim.
- Şirket izolasyonu.
- Otomatik test sonuçları.
- Manuel doğrulama senaryoları.
- Bilinen sınırlılıklar.
- Henüz geliştirilmeyen işlevler.

Mevcut gereksinim kimliklerini kullanarak izlenebilirlik matrisini güncelle.

README dosyasını ve PDD prompt indeksini güncelle.

Yeni iş kuralları için mevcut gereksinimlerin yeterli olup olmadığını incele.

Kullanıcı onayı gerektiren yeni iş kurallarını kendiliğinden kesinleştirme.

Stitch tasarım promptunu ve görselini bu aşamada arşivleme.

## 38. Manuel doğrulama kontrol listesi

Geliştiricinin uygulamayı manuel olarak doğrulayabilmesi için aşağıdaki kontrolleri hazırla:

- Saha personeliyle başarılı giriş.
- Ana sayfanın doğru görüntülenmesi.
- Görevler sekmesine geçiş.
- Görevlerim ekranının Stitch görseliyle uyumu.
- Gerçek görevlerin görüntülenmesi.
- Görev arama.
- Hızlı durum filtreleri.
- Gelişmiş filtreleme paneli.
- Özel tarih aralığı seçimi.
- Müşteri filtresi.
- Filtre temizleme.
- Görev sıralama.
- Kritik görevlerin görünümü.
- Gecikmiş görevlerin görünümü.
- Kontrol listesi ilerleme görünümü.
- Onay bekleyen görevlerin görünümü.
- Tamamlanan görevlerin görünümü.
- Ana sayfadan filtrelenmiş yönlendirme.
- Görev listesinin kaydırılması.
- Sabit alt navigasyon.
- Sekmeler arasında filtrelerin korunması.
- Aşağı çekerek yenileme.
- Boş liste durumu.
- Hata durumu.
- Çıkış işlemi.

Her kontrol için gerekli ön koşulu, uygulanacak işlemi ve beklenen sonucu belirt.

Manuel doğrulama tamamlanmadan bu kontrolleri başarılı olarak işaretleme.

## 39. Kabul kriterleri

Bu aşama aşağıdaki geliştirme koşulları sağlandığında kullanıcı doğrulamasına hazır kabul edilecektir:

- Görevlerim ekranı verilen Stitch görseline ve mevcut tasarım sistemine uygun.
- Gerçek görevler mobil backend üzerinden görüntüleniyor.
- Görev arama çalışıyor.
- Hızlı durum filtreleri çalışıyor.
- Gelişmiş filtreleme paneli çalışıyor.
- Görev sıralama çalışıyor.
- Sayfalama çalışıyor.
- Görev sayaçları dinamik olarak hesaplanıyor.
- Kritik ve yüksek öncelikli görevler ayırt edilebiliyor.
- Mevcut veri modelinin desteklediği ilerleme ve gecikme bilgileri doğru gösteriliyor.
- Yönetici onayı bekleyen görevler tamamlanan görevlerden ayrılıyor.
- Ana sayfadan filtrelenmiş görev listesine geçilebiliyor.
- Ortak alt navigasyon korunuyor.
- Rol tabanlı erişim ve şirket izolasyonu korunuyor.
- Başka personelin görevleri görüntülenemiyor.
- Yükleniyor, hata ve boş durumlar destekleniyor.
- Mevcut giriş ve ana sayfa işlevleri bozulmamış.
- CRM entegrasyonu yapılmamış.
- Otomatik test sonuçları belgelenmiş.
- Manuel doğrulama kontrol listesi hazırlanmış.
- PDD geliştirme promptu eksiksiz arşivlenmiş.
- Geçici backend süreçleri temizlenmiş.

Nihai kullanıcı onayı, geliştiricinin manuel emülatör doğrulamasından sonra verilecektir.

## 40. Sonuç raporu

Geliştirme tamamlandığında aşağıdaki başlıklarda ayrıntılı sonuç raporu sun:

1. Tamamlanan geliştirmeler.
2. Oluşturulan dosyalar.
3. Güncellenen dosyalar.
4. Flutter ekran ve bileşenleri.
5. Backend endpointleri.
6. Arama ve filtreleme altyapısı.
7. Görev durum eşlemeleri.
8. Sıralama ve sayfalama.
9. Ana sayfa entegrasyonu.
10. Veritabanı değişiklikleri.
11. Rol tabanlı erişim ve şirket izolasyonu.
12. Backend test sonuçları.
13. Flutter test sonuçları.
14. Flutter analyze sonucu.
15. PDD dokümantasyonu.
16. Manuel doğrulama kontrol listesi.
17. Geçici süreçlerin temizlenme durumu.
18. 8082 portunun son durumu.
19. Görsel referanstan yapılan değişiklikler ve gerekçeleri.
20. Bilinen eksiklikler ve sınırlılıklar.
21. Uygulamayı çalıştırmak için gerekli terminal komutları.

Bu aşamada yalnızca belirtilen kapsamı gerçekleştir.

Diğer modüllerin geliştirmesine kendiliğinden başlama.

Git add, commit veya push işlemi gerçekleştirme.

Geliştirme tamamlandıktan sonra kullanıcı onayını bekle.